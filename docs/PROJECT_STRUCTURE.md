# MRACS codebase structure

MRACS is an ASP.NET Web Forms application (.NET Framework 4.7.2). Keep changes compatible with the current project and follow [AGENTS.md](../AGENTS.md).

## Source layout

| Path | Purpose |
| --- | --- |
| `MRACS/Pages/Dashboard/` | Main dashboard page, code-behind and designer. |
| `MRACS/Pages/Loads/` | Existing data-loading pages and their code-behind/designers. |
| `MRACS/Pages/Reports/` | PDF-generation page and its code-behind/designer. |
| `MRACS/Shared/Global.asax.cs` | Application-root redirect and legacy URL compatibility. |
| `MRACS/Models/` | Existing response classes, preserving their original partial-class owners. |
| `MRACS/Services/UploadHandler.ashx*` | Evidence upload endpoint and its single implementation. |
| `MRACS/Global.asax` | Root application directive; the existing code-behind handles the old upload URL. |
| `MRACS/Shared/` | Reusable C# classes that are not web endpoints. Preserve namespaces when relocating existing classes. |
| `MRACS/Processes/Index/` | Main-page C# partial classes. |
| `MRACS/Scripts/Index/` | Main-page application JavaScript. |
| `MRACS/Styles/` | Main-page application CSS. |
| `MRACS/Assets/` | Image placeholders, favicon and loading image. |
| `MRACS/Scripts/Vendors/` | Existing third-party browser libraries and their dependencies. |
| `MRACS/Templates/Excel/` | Excel export templates and retained legacy workbook. |
| `MRACS/Templates/Pdf/` | Excel source workbooks used to generate PDFs and retained PDF template. |
| `MRACS/Templates/Guides/` | Existing system guide documents. |
| `MRACS/Properties/` | Generated project settings and assembly metadata. |
| `MRACS/Output/`, `MRACS/Uploaded_Evidence/` | Runtime report and evidence storage; not source code. |

Keep Web.config, Global.asax, project and package files in their current locations. Do not create empty architecture layers or move routes simply to reduce the number of root files.

## Main-page JavaScript

The former monolithic `index.js` is split into classic browser scripts in `MRACS/Scripts/Index/`. They share the existing global state and are loaded in the order below, after the existing third-party scripts. Keep this order in `index.aspx`; do not add `async`, `defer` or `type="module"` to individual scripts. Register every new script as Content in `MRACS.csproj` so it is deployed.

| File (load order) | Responsibility |
| --- | --- |
| `index.js` | Shared state, initial UI and priority/logout helpers |
| `ui-helpers.js` | Charts, validation, PDF and dropdown helpers |
| `page-events.js` | Document-ready initialization and event handlers |
| `lot-details.js` | Lot lookup and flow status details |
| `lot-form-events.js` | Evidence upload, QR scanning and form events |
| `session.js` | Role permissions, priority action and login |
| `lot-actions.js` | Add/edit operations and filter controls |
| `exports.js` | Excel export functions |
| `lot-tables.js` | MRANK and normal lot tables and edit form |
| `status-tables.js` | QAT WIP, Done Lots and shipping tables |
| `analysis-edit.js` | Quantity editing and analysis detail forms |
| `analysis-save.js` | Evidence retrieval, analysis saves and DEKI update events |

Debug the relevant file directly in browser DevTools. The main document-ready callback stays intact in `page-events.js` because its local helpers and event handlers share scope. This split preserves the original code and registration order; avoid moving individual handlers across scopes without tests.

## Main-page styles

Load the application stylesheets in `MRACS/Styles/` in this order, after the existing third-party styles. Keep the order to preserve the CSS cascade; register each stylesheet as Content in `MRACS.csproj`.

| File (load order) | Responsibility |
| --- | --- |
| `index.css` | Shared styles, animation, table cells and common overrides |
| `layout.css` | Page layout, filters, table scrolling, charts and responsive rules |
| `components.css` | Loading overlay, navigation, footer and Select2 overrides |

Keep plugin-generated selectors even if their classes do not occur literally in markup. Remove a selector only after checking the page, scripts and any runtime-generated markup. Do not redesign the UI during source cleanup.

## Main-page C# code-behind

The `MRACS.index` Web Forms page remains a single partial class. `index.aspx.cs` retains the page lifecycle, shared connection and session logic; the other partial files remain under `MRACS/Processes/Index/`. They compile into the same type. Preserve existing WebMethod attributes, signatures, nested response classes, namespace, and endpoint URLs. The ASPX and generated designer files stay in place.

| File | Responsibility |
| --- | --- |
| `index.aspx.cs` | Shared connection, page lifecycle, login/logout, session and response helpers |
| `Processes/Index/index.Charts.cs` | Chart data WebMethods and their response classes |
| `Processes/Index/index.Lookups.cs` | Package, floor and defect dropdown lookups |
| `Processes/Index/index.LotActions.cs` | Lot creation, updates, quantity and lot validation |
| `Processes/Index/index.AnalysisSave.cs` | Existing analysis save WebMethod for all flows |
| `Processes/Index/index.AnalysisDetails.cs` | PNASHI, OS NG, FT and TP analysis detail WebMethods and response classes |
| `Processes/Index/index.LotStatus.cs` | DEKI details, lot status, button visibility and required flow lookups |

No SQL or save logic is rewritten by this split. The long analysis-save method remains intact to preserve its existing branching and error handling. All partial files are explicitly included as Compile items in MRACS.csproj.

## Browser dependencies and deployment assets

The main page loads Bootstrap 5.3.3 minified CSS and the bundled JavaScript once, and Font Awesome 6.5.1 minified CSS and JavaScript once. Keep both Font Awesome CSS and JS because the current markup uses icons and SVG replacement. Do not load unminified copies alongside minified copies. Keep the standalone Popper import for compatibility with deployment-only scripts until those are reviewed. Existing third-party files remain available for debugging.

The favicon uses the relative URL `Assets/Icons/mracs_icon.ico` so it resolves at the application root or under an IIS virtual directory. The favicon and all three runtime XLS templates used by GeneratePdf.aspx.cs are registered as Content in MRACS.csproj.

Known deployment question: `main_scripts.js` is referenced in index.aspx but is not tracked in Git. The former standalone game referenced an untracked `styles.css`; that page has been removed. Keep `main_scripts.js` until its actual deployment usage can be verified. No changes to existing library versions, NuGet references, or runtime data.

## Phase 7: Frontend folder migration

Vendor packages are grouped by library under `Scripts/Vendors/`. Package-internal files stay together. The three application stylesheets live in `Styles/`; the 12 scripts live in `Scripts/Index/`. The placeholder image, favicon and loading GIF are grouped under `Assets/Images/`, `Assets/Icons/` and `Assets/Loading/`. All known tracked references have been updated. Existing ASPX/WebMethod URLs, template paths, Output and Uploaded_Evidence remain unchanged.

Deployment-only `main_scripts.js` is still untracked; check it for previous asset URLs. If Font Awesome webfonts exist on the server, deploy them under `Scripts/Vendors/fontawesome/webfonts/` (they are not in Git). Lightbox CSS preserves its original application-relative `images/` URLs. Check external bookmarks/direct asset URLs before retiring old deployed copies. Rebuild and verify the Network tab and evidence image reset behavior before production deployment.

## Phase 8: Report template organization

| Folder | Files |
| --- | --- |
| `Templates/Excel/` | `MRACS Data Template.xlsx`, `QAT XSD Data Template.xlsx`, legacy `PNASHTEMPLATE.xls` |
| `Templates/Pdf/` | `pnashi_template.xls`, `osng_template.xls`, `ft_template.xls`, `pnashi_template.pdf` |
| `Templates/Guides/` | Existing M-Rank Analysis Control System PDF and PPTX guides |

The three XLS workbooks under Pdf are inputs to GeneratePdf.aspx.cs, not Excel export templates. The legacy PNASHTEMPLATE.xls has no confirmed active reference and is retained under Excel. All nine files retain their original bytes. Only five existing runtime MapPath strings and six existing project Content entries change. The guide files and standalone PDF retain their previous non-Content status. Keep Output and Uploaded_Evidence paths unchanged. Test both Excel exports and each supported PDF flow in staging after rebuilding and publishing. Check direct links to the old template paths before retiring old deployed copies.

## Phase 9: Services organization

The evidence upload handler and implementation live in `MRACS/Services/`. The existing `MRACS/UploadHandler.ashx` is retained as a one-line compatibility directive that uses the same compiled `MRACS.UploadHandler` type. The application uses `Services/UploadHandler.ashx`; the original endpoint remains available without a redirect or duplicate upload implementation. Both handlers are Content entries, and the C# file is compiled once. At Phase 9 the existing `~/Uploaded_Evidence/` and `~/UploadLogs.txt` paths, multipart fields, response format and error handling were preserved. Phase 14 subsequently relocates the log only.

Keep Web Forms WebMethod providers with their ASPX pages and designers for Phase 10. Do not introduce repository layers or new service classes for this folder migration. The pre-existing misspelled `UploadHanlder.ashx` mapping in Web.config is outside this change; verify both intended handler URLs in the actual IIS environment. Future page moves must preserve application-relative upload and evidence paths.

## Phase 10: Pages organization

The Dashboard, Loads and Reports page groups live under `MRACS/Pages/`. Each page, code-behind and generated designer remains together; the existing C# namespaces, page types, WebMethods and attributes remain unchanged. The nine legacy root ASPX paths are retained as compatibility entry points. The eight load/report aliases are directives referencing the same compiled types. The root dashboard alias redirects ordinary GET/HEAD requests to `Pages/Dashboard/index.aspx`, preserving query strings; legacy POST and WebMethod paths are not redirected. The dashboard uses relative asset paths and page-group endpoints from its new location; its JavaScript derives the application root from the dashboard URL for downloads and evidence paths. The upload service remains at `Services/UploadHandler.ashx`. Output and evidence directories and all server MapPath calls stay unchanged. No IIS rewrite module or extra runtime routing dependency is introduced.

The standalone game pages were subsequently removed. Verify both old and new page URLs (especially old WebMethod POSTs, legacy login/session/logout POSTs, and dashboard GET with query parameters), browser network requests, generated downloads, evidence upload/retrieval, login and every role before deployment. Check untracked main_scripts.js for legacy relative paths before publishing. Actual Web Forms compilation and IIS runtime routing remain unverified here.

## Phase 11: Models organization

`MRACS/Models/` contains existing property-only response classes, grouped by responsibility:

- `DashboardAnalysisModels.cs`: ten existing PNASHI, OS NG, FT and TP analysis detail models.
- `DashboardModels.cs`: ten existing chart, dropdown, quantity, DEKI, lot-status and flow models.
- `LoadModels.cs`: eight existing response models from seven load pages, including the QAT status DTO and envelope.

Each model remains nested in its original `MRACS` page type through a partial class. This preserves fully qualified CLR type names, property names/types, WebMethod signatures and response contracts. Repeated names such as `databseloadclass` intentionally remain scoped to their original page rather than being merged or renamed. Existing method bodies stay in their feature or page files. Do not add new repository layers, helper classes, or model abstractions solely to fill proposed folders.

## Phase 12: Final verification

The planned source restructuring is implemented through Phase 11. See [REGRESSION_CHECKLIST.md](REGRESSION_CHECKLIST.md) for the final repository audit, local build commands and 22 runtime checks. Do not treat source equivalence as proof of a successful Windows build or IIS deployment. Keep the existing compatibility pages and handler until actual runtime tests pass. No new repository layers are required for this reorganization.

## Standalone game removal

The two standalone games (`test.aspx` and `test1.aspx`) and their code-behind/designer files are removed at the user's request, including their six project entries. The dashboard creator-credit footer remains visually unchanged; its former `btn-game` ID is renamed to `creator-credit`. Check any deployed-only `main_scripts.js` for obsolete game bindings. The nine legacy page aliases and one upload alias remain in place until runtime compatibility is verified. The original Phase 12 audit is a historical baseline, not a new audit of this change.

## Phase 13: Root file organization

Keep the `Global.asax` application directive at the application root. Its existing code-behind is now `Shared/Global.asax.cs`, with the same `MRACS.Global` type and unchanged method body. Update the directive and explicit Compile entry together. The unclassified `Book2 1 - Reworked.xlsx` workbook is retained byte-for-byte in `docs/reference/` outside the web application. It was not a project item, and indexed source searches found no reference; its actual business purpose and external/manual use remain unverified. It is not an active report template and has not been deleted. Verify external/manual file references before deploying this change. No application endpoints or runtime paths change in this phase.

## Phase 14: Upload logs and local settings

New upload records are appended to `MRACS/App_Data/Logs/UploadLogs.txt`. The handler creates the directory when needed. The existing evidence path, request fields, log format, response and error handling remain unchanged. Grant the IIS application identity write permission to the log directory in staging/production.

The old tracked `MRACS/UploadLogs.txt` and `MRACS/MRACS.csproj.user` are removed from the Git index by this change. Both locations and the new log directory are ignored. The original tracked snapshots remain available in the Phase 13 commit `44877d51ab4f6344a9cf52c37df83ef8855884bc`; they are not re-added to the repository. Git synchronization can delete unchanged tracked working copies, so back up the actual local files before pulling this change. See [Phase 14 migration and regression steps](REGRESSION_CHECKLIST.md#phase-14-upload-logs-and-local-settings). Do not delete or overwrite existing production logs. No other runtime records are untracked.

## Phase 15: Remove physical endpoint aliases

The nine root ASPX compatibility files and the root upload ASHX file are removed, along with their ten Content entries. The existing `Shared/Global.asax.cs` handles only the known old application-relative paths. GET/HEAD requests to the application root or old dashboard URL redirect to `Pages/Dashboard/index.aspx` (query preserved); other known legacy requests are rewritten internally to their existing implementations with their WebMethod suffix and query string preserved. No POST redirect, new router package, or IIS URL Rewrite module is used. The Web.config modules setting enables managed request processing for the home route in IIS Integrated mode. All 12 tracked application scripts already target the relocated endpoints; their source is unchanged. The old misspelled handler mapping is outside this change. External callers and the untracked main_scripts.js remain to be verified. IIS behavior for both old and new paths must be verified before production deployment.

Only six tracked application-root files remain: `Global.asax`, `MRACS.csproj`, `packages.config`, `Web.config`, `Web.Debug.config`, and `Web.Release.config`. Local ignored settings and generated files may still exist. Set the Visual Studio start page to `Pages/Dashboard/index.aspx` or use the application root. Retire only the ten obsolete physical alias files from the published site after staging verification; do not remove existing evidence, reports or logs.

## Phase 16: Final source audit and build verification

The merged Phase 15 baseline has six tracked application-root files. The final source audit confirms 180 explicit project file references resolve and all 495 existing tracked report/evidence files are unchanged. The user successfully rebuilt the synchronized solution with zero warnings and zero errors on December 6, 2026. See [Phase 16 evidence and remaining tests](REGRESSION_CHECKLIST.md#phase-16-final-source-audit-and-build-verification). Runtime regression testing and production readiness remain open; the Phase 14 log migration and deployed-only assets still require verification. No application code changes are required by the successful source audit.

## Post-deployment: dashboard console cleanup

The dashboard now uses the already tracked Font Awesome 6.5.1 SVG-with-JS stylesheet and existing SVG icon script rather than the font-based stylesheet, which referenced unavailable webfonts. The unused-on-this-deployment main_scripts.js import is removed after the reported 404. Earlier phase notes about these assets describe historical audit findings. Vendor files remain unchanged. Login inputs include autocomplete hints; routine debug traces in the three affected scripts are removed while error/warning handling is retained. Verify rendering, dynamic icons and upload behavior in IIS before considering the console cleanup complete.

## Cleanup rules

- Use Git history instead of keeping old copies of source files.
- Remove confirmed inactive code; retain comments that explain current behavior.
- Do not delete existing uploaded evidence or reports during a source cleanup. Ignore rules prevent new untracked runtime files from being added; existing tracked data is unaffected. Any later untracking or storage migration requires a verified backup and separate review.
- Preserve database queries, stored procedures, templates, URL paths, JavaScript contracts, and active page/designer bindings unless a separate approved change specifically requires them.
- Keep uncertain assets, third-party files, and public helper methods until their usage has been established. Direct URLs and deployment-only dependencies may not be visible in source searches.

## Regression checks before merging or publishing

1. Restore existing NuGet packages, then clean and rebuild MRACS.sln in Visual Studio.
2. Launch the normal index page; verify login/logout and role permissions.
3. Verify WIP, Done Lots, shipping, normal data, summary/chart, and special-device views; exercise search, paging, and filters.
4. Test existing add/edit/save flows with approved test lots; verify evidence upload/retrieval and PDF generation.
5. Generate both existing Excel reports using the same date/floor filters as the baseline. Compare counts, headers, values, worksheet names, and date formatting.
6. Verify deployment still includes the existing scripts/templates and writable runtime folders.

This is a source organization change, not a database migration. The OS NG timestamp task is deferred.
