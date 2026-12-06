# MRACS cleanup regression checklist

## Audit baseline

Compare pre-cleanup commit `d4a6e10f3a852782be368b2a8c571034d2f389ae` with merged cleanup commit `bae7010e668f3ec1559515ef7f3fe5545c690f15` (PRs #14–19). Follow [AGENTS.md](../AGENTS.md) and [project structure](PROJECT_STRUCTURE.md).

### Repository checks completed

- [x] All 648 protected file blobs unchanged, including templates, dependencies, settings, other endpoint implementations and 495 tracked report/evidence files.
- [x] All 12 JavaScript files pass syntax compilation without execution; their concatenation matches the Phase 2 cleaned script exactly, and active lines and 74 named function declarations match the pre-cleanup script.
- [x] All 2,398 original class-member lines and 27 WebMethod declarations of MRACS.index reconstructed exactly from the seven partial files; one ScriptService attribute; all compile entries resolve.
- [x] Active lines in loadalldata.aspx.cs match the pre-cleanup version; ExportFilteredToExcel method is identical.
- [x] Three CSS files reconstruct the original stylesheet except the intentional unused footer selectors; original rule order retained.
- [x] Non-asset main-page markup unchanged; no missing project file entries; shared helper contents unchanged.
- [x] Existing Bootstrap, Font Awesome and NuGet versions retained; database and stored procedures untouched by cleanup.

These are source-level checks, not proof that the application builds or runs.

## Local build and browser tests

Run in the existing Visual Studio Developer PowerShell:

```powershell
# Confirm there are no uncommitted local changes before synchronizing.
git status

# Synchronize the merged cleanup changes using the existing alias.
git sync

# Confirm the local commit being tested.
git rev-parse --short HEAD

# Restore the existing packages.config dependencies.
msbuild MRACS.sln /t:Restore /p:RestorePackagesConfig=true

# Build the actual .NET Framework 4.7.2 Web Forms solution.
msbuild MRACS.sln /t:Rebuild /p:Configuration=Debug
```

If package restore or the build fails, use Visual Studio's Restore NuGet Packages and Rebuild Solution commands. Do not upgrade packages or change licenses to fix a cleanup regression without review.

Use a staging/test environment and approved test lots. Do not edit real production records just to run this checklist. Compare results to the pre-cleanup build using the same data snapshot and filters, where available.

| ID | Test | Expected result | Status |
| --- | --- | --- | --- |
| T01 | Restore and rebuild | No new build errors; report warnings separately | NOT RUN |
| T02 | Launch index.aspx, hard refresh, inspect Console and Network | All 12 application JS files and 3 CSS files load; no new errors | NOT RUN |
| T03 | Login/logout, invalid credentials and session refresh | Existing authentication and session behavior retained | NOT RUN |
| T04 | Verify DEKI, XSD, SHIPPING and other authorized roles | Same tabs, buttons, editable fields and restrictions as baseline | NOT RUN |
| T05 | MRANK and NORMAL tables; search, filters, pagination and charts | Same records and UI behavior for equivalent inputs | NOT RUN |
| T06 | QAT WIP, Done Lots, shipping and priority lots | Same results, status and floor filters; approved priority actions work | NOT RUN |
| T07 | QR input, package/floor/defect lookups, add and edit lot, quantity and flow updates | Same validation, saved values and confirmation behavior | NOT RUN |
| T08 | Load and save PNASHI, OS NG, FT A1–A5, TP, TP1 and TPM where allowed | Correct fields loaded and saved under existing role rules | NOT RUN |
| T09 | Upload and retrieve evidence; open dropdowns, popovers, modals | Existing images and controls work; no unexpected writes | NOT RUN |
| T10 | Generate PNASHI, OS NG and FT PDFs | Correct report contents; file downloads and templates work | NOT RUN |
| T11 | MRACS Excel report, same filters and data snapshot | Same 216 columns, values, layout and row counts | NOT RUN |
| T12 | QAT Encode Report, same date/floor and data snapshot | Same WIP/Done counts, 227 columns, Status in B and QAT Lot Status in C | NOT RUN |
| T13 | Normal and narrow viewport, chart toggle, footer and loading spinner | Existing layout, scroll, visibility and icons retained | NOT RUN |
| T14 | Publish to approved staging site | Required files included; existing virtual-directory URLs and writable runtime folders work | NOT RUN |

## Deployment-only assets to verify

- `MRACS/main_scripts.js`: referenced in the main page but absent from Git.
- `MRACS/styles.css`: referenced by the standalone test page but absent from Git.
- Font Awesome CSS refers to eight untracked font files under `MRACS/downloaded_scripts/fontawesome/webfonts/` (four WOFF2 and four TTF). The existing SVG JavaScript can provide icons; verify actual icon rendering and any font request errors.
- Lightbox CSS refers to untracked `MRACS/images/loading.gif`, `prev.png`, `next.png`, and `close.png`. The Lightbox script is commented out; verify whether the deployed assets are needed.
- Existing generated reports and evidence remain tracked. Ignore rules cover new untracked runtime files only. Do not remove or untrack stored data without a verified backup and separate review.

Check the deployed server and local environment before removing missing references or replacing dependencies. These gaps predate Phase 6 and were not changed by this audit.

## Record results

- Tested commit:
- Environment:
- Build result:
- Tests passed / failed / not run:
- New console or network errors:
- Observed differences:
- Reviewer approval:

Do not mark cleanup regression testing complete until all applicable runtime checks pass or exceptions have been explicitly reviewed. The OS NG timestamp task remains deferred until regression verification is complete.
