# MRACS cleanup and restructuring regression checklist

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

## Phase 12: Final restructuring source audit

Audit the merged restructuring commit `653fdd44d9657e85dda1e61a4491a50450c84c09` against the original pre-cleanup baseline above. Phases 7–11 (PRs #21–25) are merged.

- [x] All 509 protected runtime/configuration/settings file blobs unchanged from the pre-cleanup baseline.
- [x] All nine template/guide files have their original Git blob hashes; five runtime template paths were relocated without modifying report logic.
- [x] All 108 vendor files retained; 107 byte-identical and Lightbox CSS differs only in four relative image paths.
- [x] All 12 application JavaScript files pass syntax compilation. After reversing the deliberate endpoint/asset/base-URL changes, all 4,787 active lines and 74 named function declarations match the original.
- [x] All 2,398 original dashboard class-member lines preserved across partial classes and model files; all 27 dashboard WebMethods retained.
- [x] All 28 response model definitions and 371 properties preserved; original partial-class owners retained.
- [x] All eight load/report C# implementations match the original after accounting for model extraction, template paths, and the Phase 1 commented-code removal.
- [x] All 196 explicit project file entries resolve; nine legacy ASPX directives target existing page types, and two upload handler directives target the same implementation.
- [x] All 80 tracked dashboard asset-resolution cases pass across website-root and /MRACS virtual-directory paths. Two cases for the same previously untracked main_scripts.js remain unresolved.

These are historical Phase 12 static source checks. See Phase 16 below for the later successful Windows rebuild. IIS endpoint dispatch, browser behavior and database-backed functional tests remain unverified.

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
| T01 | Restore and rebuild | No new build errors; report warnings separately | PASS (Phase 16; see evidence below) |
| T02 | Launch Pages/Dashboard/index.aspx, hard refresh, inspect Console and Network | All 12 application JS files and 3 CSS files load; no new errors | NOT RUN |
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

## Additional restructuring checks

| ID | Test | Expected result | Status |
| --- | --- | --- | --- |
| T15 | Open old dashboard URL with query string | Redirects to new dashboard, query preserved | NOT RUN |
| T16 | Legacy login/logout/session POSTs and old WebMethod POSTs | Same response contracts, no unintended redirect | NOT RUN |
| T17 | New dashboard and load/report endpoints | Correct status and JSON responses, no new 404/500 errors | NOT RUN |
| T18 | Old and new upload handler POSTs on approved test evidence | Same response and stored file path | NOT RUN |
| T19 | Website-root and IIS virtual-directory deployment | Assets, evidence URLs and downloads resolve within application | NOT RUN |
| T20 | Verify all five published runtime templates | Both Excel exports and three PDF templates available and functional | NOT RUN |
| T21 | Compare model-backed JSON response fields with baseline | Same field names, types, values and response structure for equivalent inputs | NOT RUN |
| T22 | Removed game pages and deployed-only assets | Both game pages are absent; creator-credit footer still renders; investigate missing assets and stale relative URLs | NOT RUN |

For legacy POST tests, use the actual existing request method, session, headers and approved data; do not substitute a browser GET for a WebMethod POST.

## Deployment-only assets to verify

- `MRACS/main_scripts.js`: referenced in the main page but absent from Git; inspect deployed copies for obsolete relative URLs.
- The former game-only `styles.css` reference was removed with the game page. Check deployed-only `main_scripts.js` for stale `btn-game` bindings.
- Font Awesome CSS refers to eight untracked font files under `MRACS/Scripts/Vendors/fontawesome/webfonts/` (four WOFF2 and four TTF). The existing SVG JavaScript can provide icons; verify actual icon rendering and any font request errors.
- Lightbox CSS refers to untracked `MRACS/images/loading.gif`, `prev.png`, `next.png`, and `close.png`. The Lightbox script is commented out; verify whether the deployed assets are needed.
- Existing generated reports and evidence remain tracked. Ignore rules cover new untracked runtime files only. Do not remove or untrack stored data without a verified backup and separate review.

Check the deployed server and local environment before removing missing references or replacing dependencies. These gaps predate Phase 6; the vendor directory has since moved. The existing misspelled UploadHanlder.ashx mapping in Web.config is unchanged. Confirm deployed behavior before altering it.

## Follow-up: standalone game removal

The Phase 12 counts above describe the audited restructuring baseline before the requested removal of the two games. The six game project entries and files are intentionally removed. Rebuild and verify T02 and T22 on the new commit, including that neither game is published and the creator-credit footer still renders. If deploying over an existing site, explicitly retire old game files from the published site using the normal deployment procedure.

## Phase 13: Root file organization

Rebuild and launch the dashboard in IIS Express to confirm `Global.asax` loads the same compiled `MRACS.Global` application type. Confirm the archived workbook remains available to any manual users and no deployed workflow relies on its previous root URL. The two relocated files retain their original blob hashes; the Phase 12 counts remain historical. No endpoint compatibility aliases or runtime logs are changed in this phase.

## Phase 14: Upload logs and local settings

Before merging/synchronizing, stop the local IIS Express instance and back up both working files outside the repository. The following PowerShell commands are run from the repository root. Keep the backup path and use the same shell for the restore steps.

```powershell
# Back up local data/settings outside the repository.
$backup = Join-Path $env:USERPROFILE ('MRACS-phase14-backup-' + (Get-Date -Format 'yyyyMMdd-HHmmss-fff'))
New-Item -ItemType Directory -Path $backup -ErrorAction Stop | Out-Null
foreach ($name in @('UploadLogs.txt', 'MRACS.csproj.user')) {
    $source = Join-Path '.\MRACS' $name
    if (Test-Path -LiteralPath $source) {
        Copy-Item -LiteralPath $source -Destination $backup -ErrorAction Stop
    }
}
Get-ChildItem -LiteralPath $backup
git status --short
```

If either tracked file has local modifications, verify the backup before restoring only that tracked path to its committed version so synchronization can proceed. Do not discard unrelated changes. Close Visual Studio before synchronizing so it does not rewrite the user settings. If the old log is still being written by an application, stop that application first.

After the PR is merged, synchronize and restore the backup **before restarting the application**:

```powershell
# Synchronize the merged change.
git sync
# Confirm synchronization succeeded and the merged change is present before restoring.
git status --short
git rev-parse --short HEAD

# Create the private runtime directory.
New-Item -ItemType Directory -Force -Path '.\MRACS\App_Data\Logs' -ErrorAction Stop | Out-Null

# Restore each backed-up file only when the destination does not exist.
$oldLog = Join-Path $backup 'UploadLogs.txt'
$newLog = '.\MRACS\App_Data\Logs\UploadLogs.txt'
if ((Test-Path -LiteralPath $oldLog) -and !(Test-Path -LiteralPath $newLog)) {
    Copy-Item -LiteralPath $oldLog -Destination $newLog -ErrorAction Stop
}
$oldSettings = Join-Path $backup 'MRACS.csproj.user'
$newSettings = '.\MRACS\MRACS.csproj.user'
if ((Test-Path -LiteralPath $oldSettings) -and !(Test-Path -LiteralPath $newSettings)) {
    Copy-Item -LiteralPath $oldSettings -Destination $newSettings -ErrorAction Stop
}

# Confirm the restored runtime/local files are ignored.
git check-ignore MRACS/App_Data/Logs/UploadLogs.txt MRACS/MRACS.csproj.user
# Rebuild after the path change.
msbuild MRACS.sln /t:Rebuild /p:Configuration=Debug
```

If either destination already exists, preserve both copies and reconcile manually; the commands intentionally do not overwrite anything. If the backup was missed, recover the original tracked snapshots using Git history at the Phase 13 commit, but note that uncommitted local additions cannot be recovered from Git. Keep the external backup until verification is complete.

For staging/production, stop or quiesce upload traffic, back up the existing root log separately, create `App_Data/Logs`, grant the application identity write permission, and copy the existing log to the new location if it does not already exist. Verify the copy before retiring the old publicly reachable log. Do not delete historical records or replace an existing destination log; reconcile both copies if needed. Use a controlled deployment, not the local Git commands, on production.

Verify with approved test evidence: both existing upload endpoints return the same success response and save evidence to the same directory; each successful upload appends a new line to the relocated log, existing log lines are preserved, and direct HTTP access to App_Data log files is denied. Check IIS permissions, browser errors and the log timestamp. The original tracked log/settings snapshots remain in Git history; untracking does not erase that history. No production migration or Windows/IIS test has been performed by the source change.

## Phase 15: Root endpoint alias removal

The physical compatibility directives are replaced by application-level handling in `Shared/Global.asax.cs`. The previous audit counts remain historical. All 12 application scripts continue to use the actual Pages/ and Services/ locations. No application page, WebMethod, or handler implementation was modified. Confirm the ten aliases are absent from the published output and six tracked application-root files remain. The Phase 14 log and settings migration is still required if not done yet.

Before publishing, rebuild, run IIS Express and test T02–T14 and T15–T22 using approved test data. In particular:

- Application root `/` and `/MRACS/` under the respective deployment configurations, and old `index.aspx` GET/HEAD with query parameters: expect a redirect to the relocated dashboard; no redirect loop. Direct dashboard URLs should not redirect.
- Old dashboard login/logout/session POSTs and WebMethod requests, seven old load page URLs including method suffixes, old PDF WebMethod and old upload POST: expect the same responses as direct relocated URLs, without a POST redirect. Preserve query strings, body, cookies and session. Compare actual network responses and status codes.
- Verify both site-root and virtual-directory hosting in IIS Integrated mode. Confirm the modules configuration is allowed by the server and no new static-file/asset, authentication or request-filtering errors occur.
- If Visual Studio retains the old start page, set Pages/Dashboard/index.aspx as Start Page; the old GET should also redirect. Review deployment-only main_scripts.js and any external clients for legacy links. Update them to canonical URLs where possible.
- Check the new log path and migrated historical records (Phase 14), evidence uploads, Excel/PDF downloads and all existing database-backed functions. Do not mark these checks passed until actual runtime verification.

## Phase 16: Final source audit and build verification

Audited merged Phase 15 commit `4e7c18ee8e05dad34a8da93c9f808414c70b4438` against the merged Phase 12 baseline `c5070a2a2d95a93af8a14190a2bb4d58f10df30d`. PRs #27–30 are merged. Both recursive Git trees were complete.

- [x] 680 files at the same paths have identical Git blob hashes (708 baseline blobs, 690 current blobs; 20 old paths absent, two new paths, eight same-path files changed).
- [x] All 402 tracked evidence files and 93 generated report files are unchanged.
- [x] All nine template/guide files, 108 vendor files, 12 application JS files, three CSS files, six feature partials, three model source files and seven Properties files are unchanged.
- [x] 26 of 27 page files are unchanged; the only page change is the creator-credit button ID from game removal. No page code-behind or designer changed.
- [x] All 180 explicit Content, Compile, None and EmbeddedResource file entries in MRACS.csproj resolve to tracked paths.
- [x] The ten legacy physical endpoint aliases and their Content entries are absent. The ten canonical route targets exist. Six tracked application-root files remain.
- [x] The workbook moved to docs/reference/ retains its original blob. Global.asax.cs was moved in Phase 13 and intentionally updated for routing in Phase 15.
- [x] packages.config and both Web.config transforms are unchanged. Web.config changed for managed request processing; upload handler changed for private log location. No database feature implementation was changed.
- [x] Windows rebuild: successful after the user resolved a local MRACS.csproj synchronization conflict and fast-forwarded to Phase 15.

### Build evidence

- [NuGet restore, December 6, 2026, 9:45 AM PHT](https://github.com/juanskieee/MRACS/issues/2#issuecomment-7449438671): success, zero warnings and errors (earlier Phase 12 baseline).
- [Phase 12 rebuild](https://github.com/juanskieee/MRACS/issues/2#issuecomment-7449551867): success, zero warnings and errors, 5.23 seconds.
- [Phase 13 rebuild](https://github.com/juanskieee/MRACS/issues/2#issuecomment-7449673810): success, zero warnings and errors, 4.76 seconds.
- [Phase 15 synchronization and rebuild](https://github.com/juanskieee/MRACS/issues/2#issuecomment-7450651405): fast-forward to `4e7c18e`, Visual Studio 2022 Developer PowerShell, MSBuild 17.14.18, Debug/Any CPU, .NET Framework 4.7.2, December 6, 2026, 11:21:58 AM PHT. Zero warnings, zero errors, 6.58 seconds.

T01 is passed on the basis of the earlier restore and the reported successful rebuild of the final synchronized application. No new package versions were introduced. The initial sync conflict was resolved by the user; review or back up local changes before using git restore in future.

### Remaining acceptance checks

T02–T22 are NOT RUN or not reported. Source integrity and successful C# compilation do not verify ASPX runtime compilation, root/legacy URL dispatch, IIS Integrated mode configuration, browser behavior, authentication, database operations, exports, or upload permissions. The Phase 14 log migration and local-settings backup are also not confirmed. Do not publish or mark the regression checklist complete on the strength of the build alone.

Run the existing T02–T22 checklist with approved staging/test data and record actual results, including the old/new URL comparison and the protected log location. Inspect the deployed-only main_scripts.js and check external clients before retiring old deployed copies. The deferred OS NG timestamp feature should remain a separate task.

## Post-deployment: preserve project and publish settings

The project file retains the publish exclusions from PR #32; runtime evidence and generated reports are not individual Content items. Do not use Include In Project for these files. Keep the deployed data and its backup separate from the project. Do not re-add generated files or local publish metadata to Git. The dashboard designer fields correspond to existing server controls in the markup and are restored to the pre-publish declarations.

The two machine-specific `.pubxml.user` files are now ignored and untracked, while the shared `.pubxml` profiles (including the current publish destinations) are unchanged. Back up actual local publish metadata before merging/synchronizing because Git may remove the previously tracked files. Close Visual Studio before backing up and synchronizing. In PowerShell from the repository root:

```powershell
# Back up machine-specific publish metadata outside the repository.
$profiles = '.\MRACS\Properties\PublishProfiles'
$backup = Join-Path $env:USERPROFILE ('MRACS-publish-settings-' + (Get-Date -Format 'yyyyMMdd-HHmmss-fff'))
New-Item -ItemType Directory -Path $backup -ErrorAction Stop | Out-Null
Get-ChildItem -LiteralPath $profiles -Filter '*.pubxml.user' -File |
    Copy-Item -Destination $backup -ErrorAction Stop
Get-ChildItem -LiteralPath $backup
git status --short
```

Verify the copies before synchronization. If local tracked changes block Git sync, inspect them and back up the changes before restoring individual files. After merging, synchronize and restore only missing local metadata if needed:

```powershell
# Sync the merged change and confirm it succeeded before restoring settings.
git sync
git status --short
# Preserve any existing destination metadata; do not overwrite it.
Get-ChildItem -LiteralPath $backup -Filter '*.pubxml.user' -File | ForEach-Object {
    $destination = Join-Path $profiles $_.Name
    if (!(Test-Path -LiteralPath $destination)) {
        Copy-Item -LiteralPath $_.FullName -Destination $destination -ErrorAction Stop
    }
}
# Rebuild and check that the runtime data is not added back as project Content.
msbuild MRACS.sln /t:Rebuild /p:Configuration=Debug
git diff -- MRACS/MRACS.csproj MRACS/Pages/Dashboard/index.aspx.designer.cs
```

The original tracked snapshots remain in Git history. Confirm a fresh local Release publish excludes runtime data and verify the dashboard and upload controls before the next planned deployment. No production republish is required solely to remove local metadata or project file registrations.

## Post-deployment: dashboard console cleanup

The [reported IIS console output](https://github.com/juanskieee/MRACS/issues/2#issuecomment-7452344320) identified a missing main_scripts.js request, missing Font Awesome solid WOFF2/TTF requests, a password autocomplete warning, debug messages and a 33 ms forced-reflow diagnostic.

- Remove the main_scripts.js import: it is absent from Git and returned 404 in the deployed dashboard. No tracked application script references it. Its earlier deployment-only use was not established.
- Use the existing Font Awesome Free 6.5.1 svg-with-js.min.css with the existing all.min.js. The audited dashboard markup and all 12 tracked application scripts use icon classes, and the three application stylesheets have no Font Awesome font-family or private-use glyph references. The SVG stylesheet does not request webfonts. No vendor version change or new external dependency.
- Add username and current-password autocomplete attributes. Remove routine console.log traces from page-events.js, lot-details.js and lot-tables.js; preserve warnings and errors. Bump only the three changed script cache keys.
- Keep the App_Data publish exclusion: the upload handler already creates App_Data/Logs before appending a log, provided IIS has write permission. Test an approved upload rather than changing the handler on the basis of an absent directory.
- The forced-reflow diagnostic is not a request failure. No performance change without a measured cause.

Verify on the published dashboard after a hard refresh: no requests to main_scripts.js or Font Awesome webfonts, no related 404s, correct static and dynamically generated icons (including spinner, tables, buttons and modals), login/autofill, and existing lot/evidence behavior. Confirm an upload creates/appends the private log and no runtime data is republished. Genuine console errors remain visible. Browser and IIS checks are pending.

## Chigiri device inspection warning

When Add Lot receives a 50-character Chigiri QR, the existing parser reads the device from the first 20 characters and trims padding. If the device is exactly `DDB450M2EFJ-H`, show a warning titled WARNING!!! with the message NEED OS NG & FTNG LEAD CUT RESIDUE INSPECTION @ 80X MAGNIFICATION. Require OK acknowledgment before returning focus to Keep Sampling. Preserve the existing IPD warning and its contents; focus returns after its popup closes. This is an inspection reminder, not a change to required analysis forms, validation, saving, or database records.

Test on the Add Lot modal using approved test QR values:

- Target device, padded to 20 characters, valid 50-character Chigiri: correct fields filled, one new warning, OK returns focus to Keep Sampling.
- Target device with a different lot number/package: same warning; no automatic save.
- Existing IPD device: original IPD warning, no new inspection warning.
- Other Chigiri device: no new warning; existing fields and focus behavior retained.
- Target device in a 252-character LotSlip QR: original LotSlip handling, no new Chigiri-specific warning.
- Invalid QR length: original invalid-QR warning.

Use the actual scanner and deployed browser to verify popup focus, acknowledgment and normal form completion. The browser/IIS test remains pending.

## Record results

- Tested commit:
- Environment:
- Build result:
- Tests passed / failed / not run:
- New console or network errors:
- Observed differences:
- Reviewer approval:

Do not mark cleanup or restructuring regression testing complete until all applicable runtime checks pass or exceptions have been explicitly reviewed. The OS NG timestamp task remains deferred until regression verification is complete.
