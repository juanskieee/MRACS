# Date Last Updated — Phase 1 (preparation only)

Baseline: 91499f1. User scope: all ten analysis forms, Edit Lot Details, Edit Lot Flow and Edit Lot Quantity. Keep existing workflows and AGENTS.md simplicity rules. No live database changes, application changes, performance tuning, or publishing in this phase.

## Evidence and current behavior

- [Original feature request](https://github.com/juanskieee/MRACS/issues/2#issuecomment-7373539892), [schema inventory](https://github.com/juanskieee/MRACS/issues/2#issuecomment-7454840165), [32 procedure definitions](https://github.com/juanskieee/MRACS/issues/2#issuecomment-7456406698).
- `Processes/Index/index.AnalysisSave.cs` uses 18 distinct procedures for 10 analysis modules. The active procedures write their time parameter to shared `last_update`. DEKI date fields and original `dateadded` retain their own meanings.
- `Processes/Index/index.LotActions.cs`: Edit Lot writes `deki_time_recorded` via sp_UPDATE_LOT_MRACS and then updates required forms; flow-only save calls sp_UPDATE_MRACS_required_forms1. Quantity uses direct SQL keyed by lot, keep sampling and current status, and moves to SHIPPING. Preserve these predicates.
- Legacy PNASHI/OS NG procedures reference missing dedicated columns in the supplied inventory; do not activate or rewrite unused legacy paths. Review external callers before release.
- Shared TP XSD procedure is called by both TP paths. Posted definition writes FT A5 updater/analyst columns and does not accept the visual parameters sent by C#. Both callers send status TP NG QAT, so status alone cannot distinguish TP/TP1. This is a pre-existing discrepancy: resolve with a reviewed, explicit discriminator or separate compatible path before changing this procedure. Do not silently fix unrelated assignments or report XSD as tested.

## Proposed schema and write mapping

All proposed columns DATETIME NULL, no defaults or backfill. Record a timestamp only in the same successful write as the edited values. Preserve last_update, dateadded, and existing predicates, even where procedures update multiple rows per lot. No historical time inference.

| Procedure | New column |
|---|---|
| sp_UPDATE_PNASHING_MRACS_DEKI_VIS | png_dateupdated |
| sp_UPDATE_PNASHING_MRACS_XSD | png_dateupdated |
| sp_UPDATE_OSNG_MRACS_DEKI_VIS | ong_dateupdated |
| sp_UPDATE_OSNG_MRACS_XSD | ong_dateupdated |
| sp_UPDATE_FT_A1_MRACS_DEKI_VIS | ft_a1_dateupdated |
| sp_UPDATE_FT_A1_MRACS_XSD | ft_a1_dateupdated |
| sp_UPDATE_FT_A2_MRACS_DEKI_VIS | ft_a2_dateupdated |
| sp_UPDATE_FT_A2_MRACS_XSD | ft_a2_dateupdated |
| sp_UPDATE_FT_A3_MRACS_DEKI_VIS | ft_a3_dateupdated |
| sp_UPDATE_FT_A3_MRACS_XSD | ft_a3_dateupdated |
| sp_UPDATE_FT_A4_MRACS_DEKI_VIS | ft_a4_dateupdated |
| sp_UPDATE_FT_A4_MRACS_XSD | ft_a4_dateupdated |
| sp_UPDATE_FT_A5_MRACS_DEKI_VIS | ft_a5_dateupdated |
| sp_UPDATE_FT_A5_MRACS_XSD | ft_a5_dateupdated |
| sp_UPDATE_TP_MRACS_DEKI_VIS | tp_dateupdated |
| sp_UPDATE_TP_MRACS_XSD | tp_dateupdated |
| sp_UPDATE_TP1_MRACS_DEKI_VIS | tp_dateupdated1 |
| sp_UPDATE_TPM_MRACS_DEKI_VIS | tpm_dateupdated |
| sp_UPDATE_LOT_MRACS | lot_dateupdated |
| sp_UPDATE_MRACS_required_forms1 | flow_dateupdated |
| sp_UPDATE_REQUIRED_FORMS_MRACS | flow_dateupdated |
| Direct update_qty_data SQL | qty_dateupdated |

The TP XSD row above is provisional: TP1 XSD must stamp its own date instead of TP's; see blocker. Flow date lives in MRACS_required_forms, not MRACS_data, and both the combined lot edit and explicit flow edit change required forms. Confirm the actual required-forms schema and duplicate row behavior before defining display semantics. All other columns live in MRACS_data.

## UI and compatibility

Use the existing shared analysis modal with read-only Date Last Updated text outside serialized inputs; return the stored timestamp with existing detail results, format consistently using server time, clear stale values while loading, display No update recorded for NULL, and preserve existing form validation. Display analogous fields for lot, flow and quantity. Reopen the form to verify persisted date; never show a client-clock guess as a stored date. Do not introduce extra per-row requests. Existing quantity row may change status after save; verify lookup with shipping status.

## Phase 1 review and rollback preparation

1. Run only `sql/edit-timestamps/preflight.sql` on QC_DB (read-only, metadata only). Save output with original line breaks. SSMS Script Stored Procedure as > ALTER To > File for each affected procedure; keep files locally, including ANSI_NULLS/QUOTED_IDENTIFIER and permissions. Obtain verified database backup and restored test copy; don't post credentials or private records.
2. Verify schema, parameter contracts, dependencies and triggers. Inspect SELECT * / positional inserts for schema compatibility. Catalog references do not establish absence of dynamic/external callers. Review shared TP XSD and required-forms duplicates.
3. `add-columns.draft.sql` and `rollback-columns.draft.sql` are review-only test-copy drafts, explicitly blocked on QC_DB. Do not execute in Phase 1. SQL Server execution has not been tested. DBA must review locks, schema compatibility and backup before approving any production migration. A test database must not be another production database.
4. Rollback: restore the previous application and exact original stored-procedure definitions first; normally retain nullable columns, especially if new values exist. Optional draft column removal refuses any recorded values and is test-only. Never restore a whole production database over newer data just to undo a schema change. Backups of definitions must come from live SQL, not flattened chat copies.

## Future acceptance

- Validate each supported DEKI/XSD save path on a test copy, including unsupported modes returning existing failure outcomes; timestamp changes only for the edited module and affected original rows.
- Verify missing lot, invalid input, cancel, database errors and old NULL records; no unrelated timestamp changes.
- Verify lot edit + flow write consistency, duplicate form rows, quantity transition, repeated saves, concurrent saves, legacy callers and reports/exports.
- Preserve Chigiri warning and protected publish configuration; build Debug/Release and test actual scanner and edit workflow before deployment.
- Phase 2 schema migration only after reviewed preflight and explicit DBA approval. Phase 3 procedure changes require original multiline definitions and TP contract resolution. Then model/UI work and regression tests.

## Phase 2 — schema release gates (2026-12-06)

[Preflight results](https://github.com/juanskieee/MRACS/issues/2#issuecomment-7456583616): SQL Server 2017, 216 MRACS_data columns, 12 required-forms columns, no proposed columns or returned triggers, 21 procedure definitions. User reports unused Phase 3 candidate removed. Verified 19 call sites to 18 distinct analysis procedures: 17 procedure contracts match, shared TP XSD extra visual parameters remain unresolved.

**Discovered compatibility blocker:** MRANK export used SELECT * and QAT export used D.* with a strict 227-column template. Adding 12 fields would expand the latter to 239 and break export. Phase 2 pins both exports to the exact original 216 fields in catalog column order, retaining all 11 existing QAT status fields and the original filters, ordering, workbook layout and mapping. No other queries, templates or save logic change. The explicit projection is compatible with both pre- and post-migration schemas. Build and actual Excel export comparison are required before DDL. Newly added timestamp fields are intentionally not appended to existing templates; they will be shown in edit forms later.

Release order:
1. Merge and sync Phase 2. Build Release and compare MRANK/QAT exports against baseline for the same filters. Publish compatible code first, with existing protected profile; verify old-schema exports, no template change.
2. Run read-only `sql/edit-timestamps/compatibility-check.sql`. Review insert procedures, views (including Power BI), SELECT * and positional consumers, external jobs/apps; confirm no incompatible consumers. The supplied earlier results listed references but did not include all insert/view definitions. Do not run DDL until reviewed.
3. With DBA approval and verified backup, use the existing `add-columns.draft.sql` in an isolated restored test copy. Test add, original inserts, exports, saves, reports and rollback draft before proceeding. A test copy must be isolated from production configuration; the app uses hard-coded QC_DB names, so test on a separate SQL instance with the application configured to that instance, or use an approved equivalent isolation method. Never aim test app at live QC_DB. The draft disallows a database named QC_DB; use it in a differently named restored DB to validate schema and use a separate isolated QC_DB for integrated tests with DBA-reviewed equivalent DDL. The production apply script targets QC_DB only; its default flag blocks execution. Do not bypass safeguards casually.
4. Only after successful test and DBA approval, run `apply-columns.sql` in a maintenance window. Transaction adds nullable DATETIME columns only; lock timeout 5 seconds, no default, no row UPDATE, no indexes/procedure edits. Expect MRACS_data 228, required_forms 13. Existing old application versions with wildcard export must not be deployed after migration. Run `verify-columns.sql` and post metadata results. If schema lock times out or error occurs, investigate rather than repeatedly retrying.
5. If schema needs rollback, prefer retaining unused nullable fields while reverting code; keep the compatible export projection deployed. Restore original save procedures before any column removal, and do not remove timestamps already recorded. Existing test-only rollback is not a production drop script. SQL scripts have not been executed by ChatGPT; schema migration remains pending.
