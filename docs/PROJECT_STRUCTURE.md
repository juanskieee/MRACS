# MRACS codebase structure

MRACS is an ASP.NET Web Forms application (.NET Framework 4.7.2). Keep changes compatible with the current project and follow [AGENTS.md](../AGENTS.md).

## Source layout

| Path | Purpose |
| --- | --- |
| `MRACS/*.aspx` | Existing pages and AJAX WebMethod endpoints. Keep their deployed URLs stable. |
| `MRACS/*.aspx.cs`, `*.designer.cs` | Page code-behind and generated designer files. Keep these grouped with their pages in Visual Studio. |
| `MRACS/UploadHandler.ashx*` | Existing evidence upload endpoint and implementation. |
| `MRACS/Shared/` | Reusable C# classes that are not web endpoints. Preserve namespaces when relocating existing classes. |
| `MRACS/Processes/Index/` | Main-page application JavaScript and CSS. |
| `MRACS/downloaded_scripts/` | Existing third-party browser libraries and their dependencies. |
| `MRACS/Templates/` | Excel/PDF source templates required at runtime. |
| `MRACS/Properties/` | Generated project settings and assembly metadata. |
| `MRACS/Output/`, `MRACS/Uploaded_Evidence/` | Runtime report and evidence storage; not source code. |

Keep Web.config, Global.asax, project and package files in their current locations. Do not create empty architecture layers or move routes simply to reduce the number of root files.

## Main-page JavaScript

The former monolithic `index.js` is split into classic browser scripts in `MRACS/Processes/Index/`. They share the existing global state and are loaded in the order below, after the existing third-party scripts. Keep this order in `index.aspx`; do not add `async`, `defer` or `type="module"` to individual scripts. Register every new script as Content in `MRACS.csproj` so it is deployed.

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

Load these application stylesheets in this order, after the existing third-party styles. Keep the order to preserve the CSS cascade; register each stylesheet as Content in `MRACS.csproj`.

| File (load order) | Responsibility |
| --- | --- |
| `index.css` | Shared styles, animation, table cells and common overrides |
| `layout.css` | Page layout, filters, table scrolling, charts and responsive rules |
| `components.css` | Loading overlay, navigation, footer and Select2 overrides |

Keep plugin-generated selectors even if their classes do not occur literally in markup. Remove a selector only after checking the page, scripts and any runtime-generated markup. Do not redesign the UI during source cleanup.

## Cleanup rules

- Use Git history instead of keeping old copies of source files.
- Remove confirmed inactive code; retain comments that explain current behavior.
- Do not delete existing uploaded evidence or reports during a source cleanup. Ignore rules prevent new untracked runtime files from being added; existing tracked data is unaffected. Any later untracking or storage migration requires a verified backup and separate review.
- Preserve database queries, stored procedures, templates, URL paths, JavaScript contracts, and active page/designer bindings unless a separate approved change specifically requires them.
- Keep the standalone test/game pages, uncertain assets, third-party files, and public helper methods until their usage has been established. Direct URLs and deployment-only dependencies may not be visible in source searches.

## Regression checks before merging or publishing

1. Restore existing NuGet packages, then clean and rebuild MRACS.sln in Visual Studio.
2. Launch the normal index page; verify login/logout and role permissions.
3. Verify WIP, Done Lots, shipping, normal data, summary/chart, and special-device views; exercise search, paging, and filters.
4. Test existing add/edit/save flows with approved test lots; verify evidence upload/retrieval and PDF generation.
5. Generate both existing Excel reports using the same date/floor filters as the baseline. Compare counts, headers, values, worksheet names, and date formatting.
6. Verify deployment still includes the existing scripts/templates and writable runtime folders.

This is a source organization change, not a database migration. The OS NG timestamp task is deferred.
