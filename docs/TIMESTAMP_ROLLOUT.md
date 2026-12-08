# MRACS timestamp rollout: phases 1–6

Baseline: `9d68e2197a9c4b5c809bd29e5f8c0dc5d5201e2c`; schema reference `MRACS/Scripts/script.sql` (2026-12-08 export). **Do not execute the full schema export against production.** Phase 1 merged and production metadata reviewed; Phase 2 test setup is prepared. No executable migration, production changes, or app changes.

## Target behavior

- Preserve `dateadded`, `deki_time_recorded`, all existing inspection timestamps and business rules.
- `last_update` is the master date of the latest successful save/edit (including Add Lot, Lot Details, every analysis, Quantity and Flow).
- Each save sets its dedicated timestamp and master date using one server-side timestamp in the same transaction. Failed/no-match saves and reads/exports do not change dates.
- Add 12 nullable `datetime2(0)` fields in `dbo.MRACS_data`: deki_dateupdated, png_dateupdated, ong_dateupdated, ft_a1_dateupdated through ft_a5_dateupdated, tp_dateupdated, tp_dateupdated1, tpm_dateupdated, qty_dateupdated.
- Add `flow_dateupdated datetime2(0) NULL` in `dbo.MRACS_required_forms`. Flow is lot-level; the master timestamp must cover the affected lot even when flags are stored separately.
- No historical backfill or default on new columns. Existing `last_update` stays datetime. Use a consistently defined local server clock, verify server time zone; normalize precision before assigning both columns.
- DEKI and XSD saves share the respective form timestamp. No new fields inside edit forms; dashboard/report placement is Phase 6, to be confirmed.

## Phase 1 — Read-only preflight (reviewed)

Run `MRACS/Scripts/Database/Timestamps/01_preflight.sql` in a fresh SSMS window connected to the intended database after authorization. It reads metadata, not table data. Short lock timeout and low deadlock priority protect competing work but do not eliminate blocking. If a query times out or metadata is unavailable, stop and ask the DBA; do not retry in a loop. Share relevant results privately, not credentials or unrelated data.

Verify against the Dec 8 export, including any procedures changed since export. Confirm VIEW DEFINITION visibility, DB permissions, trigger and synonym results, and any existing proposed columns. Have DBA review SQL Agent jobs, external applications, dynamic SQL, cross-database dependencies, positional INSERT statements and SELECT * consumers. The script does not prove external caller coverage.

### Source-confirmed risks to resolve before migration

1. `sp_INSERT_LOT_MRACS` explicitly inserts NULL into last_update; initialize master and DEKI timestamps on Add Lot. Both `sp_UPDATE_DEKI_MRACS` and `sp_UPDATE_LOT_MRACS` currently only set deki_time_recorded.
2. Active analysis procedures share last_update parameters. Legacy PNASHI/OS NG variants also reference nonexistent png_dateupdated/ong_dateupdated; adding columns could reactivate formerly failing legacy writes. Review all callers before adding columns.
3. Current TP DEKI XSD branch calls the TP QAT procedure with extra `@tp_v_pn1/@tp_v_n1` parameters absent in exported procedure; it uses QAT status and fields. Confirm supported UI roles and live signature; do not mislabel a QAT write or silently change business logic.
4. Analysis UPDATE predicates often use lotnumber alone, while Edit Lot Details and Quantity have narrower predicates. id is the primary key, lotnumber is not unique. On isolated test data, determine intended row scope with multiple rows per lot; preserve existing result writes unless separately approved. Master date must reflect latest successful lot edit on dashboard: current sp_GetLatestMRACSStatus selects latest created row by dateadded/id. Evaluate explicit lot-level propagation vs MAX(last_update) projection without changing which row represents the lot.
5. Edit Lot Flow writes MRACS_required_forms; Edit Lot Details can also update that table. Establish whether flow_dateupdated should track initial creation and flag updates inside Add/Edit Lot Details or only explicit Edit Flow. Explicit flow saves must update master atomically, with no timestamp if no matching lot.
6. Quantity updates status to SHIPPING using lotnumber, keep sampling and prior status. Existing C# direct UPDATE and legacy quantity procedure both need coverage review. Other writes (shipping priority list) are separate entities; decide whether they count as lot saves.
7. The current app contains hardcoded QC_DB names and other configuration. Changing only the database name on the production instance is not a safe test. Verify all connection strings, upload paths, synonyms and external connections.

## Phase 2 — Isolated testing (gate)

DBA-provided authorized backup, preferably restored on separate SQL Server instance with database name QC_DB. Use a login that cannot connect to production, restricted network access, nonproduction uploads and masked/test data as required. Verify server identity and database name. Backup/restore and restore validation must be performed by authorized personnel; no production access from this PR.

On test only: check duplicate lotnumber / lotnumber+keep sampling+status groups, null date values, procedure callers and row scope; record baseline timings for saves and dashboard. Do not run full-table duplicate/backfill scans on live without DBA approval. Keep backup of original procedure definitions and permissions.

## Phase 3 — Add nullable columns (gated)

Review additive migration with short lock timeout, explicit environment check, transaction and schema assertions. Test old application with new schema, views, exports and any external callers; avoid mass updates or default constraints. Even nullable ALTER TABLE needs Sch-M lock. Deploy production only in DBA-approved window after test and rollback rehearsal.

## Phase 4 — Update saves (gated)

Use explicit assignments in existing procedure UPDATE/INSERT statements, preserve signatures and predicates. Update direct Quantity SQL, and atomically update Flow + master. Review transactional boundary for multi-step Add/Edit Lot Details: both lot and required-form operations must succeed or roll back. Verify each old caller; avoid broad triggers, new dependencies, unrelated fixes. Rehearse application rollback and original procedure restoration, retaining added columns and captured data. Deploy database-compatible changes before dependent application changes.

## Phase 5 — Verification (gated)

Run every form save, DEKI and XSD paths where supported, repeated edits, invalid input, no-match, failed transaction, multi-row lot, concurrent saves, null existing records, add/edit/quantity/flow, rollback, QR warning, login, ongoing/done/shipping, Excel/PDF exports. Compare all business outputs and before/after timing on equal workloads. Verify only intended dedicated fields change, master reflects latest successful save, dateadded unchanged, historical null preserved. Check SQL blocking/log growth on test. No production validation until DBA approval.

## Phase 6 — Dashboard/reports (gated)

Retain master Date Updated column, display dedicated dates in separate columns according to approved UI/report placement, not edit dialogs. Keep existing sort/filter/paging semantics and export templates unless explicitly approved. Validate accurate lot-level master projection and benchmark load/export. Do not change indexes as part of this feature without measured need.

## Rollout status

Phase 1 merged and read-only production metadata reviewed ([results](https://github.com/juanskieee/MRACS/issues/2#issuecomment-7507166128)). All 13 columns absent; 35 procedure definitions match the schema export after whitespace normalization. Phase 2 instructions and guarded test-only baseline script are prepared; see [test environment checklist](TIMESTAMP_TEST_ENVIRONMENT.md). No test restore or baseline execution has been verified. Phases 3–6 remain gated. No production schema or application deployment has occurred.
