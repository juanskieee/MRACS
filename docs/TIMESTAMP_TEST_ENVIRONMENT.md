# Phase 2 — Isolated MRACS test environment

Phase 1 merged: `e5e138e484987d4413a63c221f7dc4b9b8083b4b`.
[Production preflight results, Dec 8 2026](https://github.com/juanskieee/MRACS/issues/2#issuecomment-7507166128).

## Confirmed baseline

- Production server AIM-QC-DB, QC_DB, SQL Server 2017, clock UTC+8 at preflight.
- 882,569 MRACS_data rows and 1,060,250 MRACS_required_forms rows (metadata estimates).
- All 13 proposed columns absent; 35 relevant procedure definitions match the committed schema after whitespace normalization.
- No relevant triggers, foreign keys or synonyms returned; metadata does not prove absence of external callers.
- Existing PK is id; lotnumber is not unique. TP XSD signature does not include @tp_v_pn1 or @tp_v_n1.

## 1. Restore on separate SQL Server instance

DBA approval required. Prefer existing authorized backup rather than taking an extra backup on live. If a fresh backup is required, ask DBA for COPY_ONLY full backup with checksum and verify restore. Use approved storage, masking and access controls. Do not put production backups, connection strings or records in GitHub.

Use compatible SQL Server (2017 preferred for parity); a backup from a newer SQL Server cannot generally be restored to an older one. Restore as QC_DB on a separate nonproduction instance with distinct file paths. Do not use WITH REPLACE or restore to AIM-QC-DB. Never execute the full schema export script.sql against an existing database. DBA should confirm sufficient storage and backup/restore success, database integrity, compatibility level and permissions.

A separate instance is important: hardcoded three-part names [QC_DB].[dbo] exist in MRACS. Renaming only the database or changing Initial Catalog on the production instance is not sufficient.

## 2. Isolate application

- DBA verifies the test host/instance has no route/credentials to production and no outbound linked servers, SQL Agent jobs, synonyms or other integrations that could modify it.
- Use a test-only login. Verify the actual connection string(s) loaded by the application; inspect Settings.settings, generated settings, Web.config transforms and local overrides, without sharing credentials. Check all other connection strings, file upload/evidence/report paths and external services. Use isolated local upload locations and test accounts.
- Build/run in Visual Studio with Pages/Dashboard/index.aspx as start page. Verify server identity from the same connection configuration as the running application before any form save. Use no production accounts for tests.
- In SSMS connected to test, select QC_DB and run:
  ```sql
  SELECT @@SERVERNAME AS ServerName, SERVERPROPERTY('ServerName') AS ActualServer,
         SERVERPROPERTY('MachineName') AS MachineName, DB_NAME() AS DatabaseName;
  ```
- Confirm test server is not AIM-QC-DB or a named instance on that host. A server-name check alone cannot guarantee isolation. No scripts are executed automatically.

## 3. Read-only baseline (test only)

Open MRACS/Scripts/Database/Timestamps/02_test_baseline.sql. Set @ExpectedTestServer to the exact verified test instance name; default sentinel stops execution. Run the whole script in one fresh query window with QC_DB selected. It refuses known production identity and wrong database. It scans data and may be expensive; never execute on live. Stop if timeout/error.

Review aggregate duplicate lot, lot+keep, lot+keep+status and required-form counts, null dates, dashboard master-date mismatch and orphan rows. It returns no raw lot IDs or user information. Keep results locally or share only aggregate output in official private chat. Rerun Phase 1 metadata check on clone and compare all 13 columns and live module signatures.

## 4. Baseline behavior and timing (manual, test only)

Use synthetic or approved test lots, including a lot with more than one record. For each operation record original behavior, affected row count/identity, result status, Date Added, current last_update and any completion/DEKI timestamp changes. Confirm actual form visibility by department; TP DEKI/XSD may currently fail due to unsupported parameters, report as pre-existing rather than changing silently.

| Scenario | Baseline to record |
|---|---|
| Add Lot (both QR formats) | new row, required forms, dateadded, existing null master |
| Edit Lot Details | target row scope, existing DEKI time, flag update |
| PNASHI/OS/FT A1–A5 | DEKI and XSD paths, results and status |
| TP QAT/TP DEKI/TP MECHA | supported roles and stored procedure results |
| Edit Quantity | exact lot/keep/status scope, SHIPPING transition |
| Edit Flow | flag scope and duplicate required-form rows |
| No-match, validation failure, database error | no unintended writes; actual response |
| Multiple rows for same lot | selected row, changed rows, dashboard master |
| Dashboard, WIP, done, shipping, Excel/PDF | same filters, row counts, expected content |
| DDB450M2EFJ-H | Chigiri warning, OK and keep-sampling focus |

Record before/after Network timings (same filters/page size and same workload; at least five runs after one warmup on test), server SQL timings as available, build and runtime errors. Do not claim performance gains without measured data. Capture backup of original procedures/permissions before test changes. Keep baseline test lots separate from any future retest.

## Exit gate

Phase 2 is prepared, not executed. Before Phase 3: verified isolated instance and compatible restore, old application functioning there, aggregate results reviewed, external caller inventory and agreed master/row scope, TP XSD supported-path decision, and approved test baseline. Phase 3 adds only nullable columns on test first; production deployment remains explicitly gated. No live DB access, DDL, DML, application changes or production migration in this PR.
