# MRACS analysis timestamps — focused rollout

Supersedes the broader 13-column plan and Phase 2 PR #48. Production preflight: [Dec 8 results](https://github.com/juanskieee/MRACS/issues/2#issuecomment-7507166128). Baseline e5e138e. Only the ten analysis forms are in scope. No dashboard or modal changes, no new fields for Lot Details, Quantity, Flow or Add Lot; their existing behavior stays untouched.

## Database

Ten nullable DATETIME columns appended to MRACS_data in this order: png_dateupdated, ong_dateupdated, ft_a1_dateupdated, ft_a2_dateupdated, ft_a3_dateupdated, ft_a4_dateupdated, ft_a5_dateupdated, tp_dateupdated, tp_dateupdated1, tpm_dateupdated. Existing last_update remains the master for successful analysis saves, written with the same existing DateTime.Now-derived parameter. No backfill, defaults, trigger, new procedure, index or required_forms change.

`MRACS/Scripts/Database/Timestamps/03_analysis_timestamps.sql` includes APPLY and ROLLBACK, with explicit server/action selection, a transaction, lock timeout and definition drift checks. It extends 18 existing analysis save procedures with one dedicated assignment each. Eight legacy PNASHI/OS NG procedures already reference the proposed dedicated columns despite their absence; add the matching master assignment to these as well to avoid inconsistent timestamps if legacy callers resume. Existing predicates, signatures, role logic and inspection fields are unchanged. Do not run the full schema export on production. The TP DEKI XSD backend branch has an existing QAT procedure parameter mismatch; the frontend normally chooses DEKI for TP DEKI, and this feature does not change that unsupported path.

## Excel exports

MRACS Data: accept original 216 or new 226 columns. QAT WIP and Done Lots: accept original 227 or new 237 columns, preserve every original output position (QAT status remains beside original status), append the ten new dates at the end. Both exports populate date headers, date number format and matching master-header style/width at runtime; original .xlsx assets remain unchanged. Blank SQL NULL stays blank. Normal CSV and PDF unchanged. Existing streaming and conditional formatting retained.

## Deployment order

1. Test the compatible app against the old schema on a separate authorized SQL Server instance with QC_DB restored; hardcoded database names make a differently named DB on the live instance unsafe. Check workbook contents/positions and timings. Verify external positional INSERT and SELECT * consumers and legacy procedure callers with DBA.
2. Back up current procedures/database with authorized DBA. Deploy the compatible export app to production BEFORE schema change; verify old-schema MRACS and QAT exports. Do not deploy the SQL script automatically.
3. Test APPLY on the isolated restore; set @ExpectedServer to the exact verified server, @Action = 'APPLY'. Execute entire script. Check columns, all supported DEKI/XSD saves, repeated edits, failed validation, multiple records, unaffected fields, correct dates and exports. Measure before/after on equal workload.
4. Only after test/DBA approval, run APPLY on live in approved window. Lock timeout reduces but does not eliminate blocking. All changes are transactional. Review any drift error; do not bypass guards. Keep the production app compatible with both schemas.
5. If rollback is necessary, run same script with @Action = 'ROLLBACK' after verifying procedure definitions and server; restore original save procedure bodies, keep new columns and captured dates. Do not roll back to the pre-compatibility export application while the columns exist. Legacy procedures restored to their original bodies may still be callable because the new columns remain; review external usage with DBA.

## Verification

SQL static checks only in PR; Windows MSBuild, GemBox workbook rendering, SQL Server execution, actual performance and production deployment are pending. Confirm no changes to dashboard/modal/JS/save C#, existing filters, exported headers/order, inspection completion dates or QR warning. Historical timestamps remain NULL until save. Preserve existing row scope (analysis procedures currently update by lotnumber); no change to business logic. The new columns reflect writes to the same rows as existing analysis updates.
