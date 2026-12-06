# Load query performance — phase 1

Baseline: ce3a414b7e8d4cb6a4c3117b9a0cb08d802a9beb (PR #35 merged). Goal: materially reduce response time while preserving the intended rows, field values, filters, order, counts, paging, status definitions, and live-data behavior. A 100x improvement is a target, not a measured result. No SQL Server access or execution plans are available in this review.

## Audit and sequence

| Endpoint | Observed code | Next step |
|---|---|---|
| MRACS / loadalldata.GetData | sp_GetLatestMRACSStatus, three result sets | Inspect deployed procedure and actual plan; preserve all three result sets |
| NORMAL / loadalldata_normal.GetData | Three commands per page; SELECT * | Phase 1: one batch and 14 required columns, preserve both counts and mapping |
| QAT WIP / load_lotstatus.GetDataLazy | TOP 10000 before filtering, offset and extra row, existing fixed 10000 count contract | Inspect base object, indexes and plan; preserve window/filter ordering |
| Done / loadalldata_done.GetDone | Window aggregates before paging; recordsTotal currently equals filtered count on nonempty page | Inspect plan; do not silently alter count contract or eligibility |
| Shipping / loadshipping.GetShipping | Similar window aggregates and offset | Inspect plan; retain shipping-only predicates and counts |
| Shipping priority / loadshipping.GetPrioLots | Joins and ROW_NUMBER for most recent lot row | Review indexes and join cardinality; preserve selection and ordering |
| Summary / loadalldatasummary.GetData | Unpaged query against MRACS_Summary | Verify consumers and actual view definition before changing scope |
| Special devices / load_special_device.GetData | Active DeviceName rows from eMaintenanceSystemDB | Review plan, actual callers and duplicate/null behavior |
| Filter dropdowns | Repeated distinct/group-by package/device/location queries | Review index coverage and actual call frequency; no stale cache |

Excel exports remain out of scope for this first change. Dashboard charts, individual lot lookups and edit requests should be profiled after list endpoints. Do not replace contains search with prefix/exact search, add NOLOCK, remove count queries, lower limits, or cache live lot status merely to improve timing.

## Phase 1 implementation

NORMAL GetData executes a batch containing the original unfiltered COUNT, the original filtered COUNT and the same filtered ordered page. A DataSet collects three result sets in one database command. The page selects exactly the 14 columns referenced by the existing 14 property assignments. The input parameter types, values, date comparisons (including the existing inclusive end timestamp), offset, page length, JSON wrapper, null handling and mapping are unchanged. No database schema/index changes. The counts still execute separately inside the batch; SQL work is not reduced threefold simply because command round trips are reduced. Existing equal-date ordering remains unspecified; compare tied rows carefully.

Static checks: identical normalized predicates, identical parameter bindings, exact projection coverage and unchanged mapping. Actual compilation, SQL timing, SQL plan and response comparison pending.

## Before and after benchmark

1. Use a non-production test environment or a read-only production workload with authorization. Save the baseline response/timing before merging/deploying this PR. Compare with the same database snapshot or a quiet stable test database, same browser/app pool and network. Do not clear SQL Server caches or restart production for benchmarking.
2. Browser DevTools > Network > Fetch/XHR. Disable browser cache; open each table. Record endpoint, POST payload (filters, page, page size), HTTP status, returned row count, recordsTotal and recordsFiltered, response bytes and Timing (waiting/TTFB and total). For special devices/summary record array size. Do not post actual employee/lot data, credentials, raw HAR files or database definitions in a public issue.
3. Test default 10 rows, 50 and 100 rows where supported, page 2, selective exact-looking lot search (preserve contains semantics), no-match search, date range and device/package/floor filters where supported. Keep QAT's existing 10k window semantics. Include empty pages, null fields, dates and tied dates.
4. Repeat identical requests once to warm up, then 10 measured times for each important scenario, sequentially. Compare median and slowest observed request (or p95 with a larger sample). Check all returned fields and ordered rows against baseline, allowing unspecified tie ordering only. If any real difference or slowdown, investigate before deploying.
5. For database diagnosis run the read-only metadata script in docs/sql/load-query-inventory.sql. Obtain the actual query execution plan and SET STATISTICS IO/TIME output in a test environment for the actual deployed statement/procedure and identical representative parameters. Do not run DDL until existing indexes, underlying views, data types, selectivity and plans have been reviewed.
6. Calculate measured speedup = baseline median / new median. Example: 2,000 ms to 20 ms = 100x. Report the observed numbers, not an estimate. Network and rendering overhead may prevent a 100x end-to-end gain even if a particular SQL plan improves 100x.

| Endpoint / scenario | Baseline median ms | Candidate median ms | Logical reads before / after | Rows and values identical? |
|---|---:|---:|---|---|
| NORMAL default 10 rows | Pending | Pending | Pending | Pending |
| NORMAL search / filters | Pending | Pending | Pending | Pending |
| NORMAL page 2 / empty | Pending | Pending | Pending | Pending |
| MRACS main | Pending | Pending | Pending | Pending |
| QAT WIP | Pending | Pending | Pending | Pending |
| Done Lots | Pending | Pending | Pending | Pending |
| Shipping | Pending | Pending | Pending | Pending |
| Shipping priority | Pending | Pending | Pending | Pending |
| Summary / special devices / dropdowns | Pending | Pending | Pending | Pending |

## Deployment gate

After baseline capture, merge and sync; rebuild Release. Publish to staging using the existing protected profile. Verify identical responses and actual timings. Only then deploy the candidate to IIS using the normal backup procedure. Preserve Uploaded_Evidence, Output, App_Data and production configuration. Revert the PR if results differ. Proceed to SQL/index optimization after baseline data and plan review.


## Phase 2 — Index audit and live dropdown batching

Baseline main: 171d84c4fbd239aac9a36c619d0dc6330bede049. The [reported inventory](https://github.com/juanskieee/MRACS/issues/2#issuecomment-7454840165) shows approximately 880,624 MRACS_data rows, 468 MRACS_pkg_tbl rows, and 9 Shipping_PrioLot rows. MRACS_data.device is varchar(20), and enabled IX_MRACS_data_device already has device as its leading key. IX_MRACS_FAST already has (lotnumber, dateadded DESC, id DESC). MRACS_pkg_tbl has an enabled pkg-leading index including floor. The disabled lotnumber index is not changed. Do not create duplicates or enable/drop/rebuild existing indexes without plans and DBA review.

The [reported Network timings](https://github.com/juanskieee/MRACS/issues/2#issuecomment-7454872899) are GetDevices 2350 ms, GetLocations 1550 ms, GetPackages 104 ms, GetData 681 ms, index.aspx 145 ms. These are single browser measurements; not necessarily comparable pre/post Phase 1 and not SQL-only timings. 468 rows alone does not establish that location sorting is the bottleneck. Investigate connection, blocking, server and request queueing costs.

Add GetFilters to loadalldata.aspx.cs, executing the exact three existing lookup statements in a single command on a single connection. The tracked MRACS loadFilters caller now makes one POST rather than three; values, source tables, NULL predicates, database grouping, ordering and existing read hints remain unchanged. Existing individual WebMethods are unchanged; fall back to the three original requests if the batch fails or the response is malformed. The NORMAL dropdowns are unchanged. No cache, no new isolation hints, no data/schema/index changes. The three lists arrive together rather than independently; a slow device query can delay packages and locations. Because the previous browser requests could overlap, fewer requests do not guarantee lower elapsed time. Compare time until all three lists are ready as well as individual timings. On regression revert to separate calls.

Static tests: exact normalized SQL equality for all three statements, original methods preserved, JS syntax, mocked successful/empty results and failed/malformed batch fallback. Actual SQL, C# compilation, and browser timing remain pending. Capture Phase 1 Normal timings separately.

Run docs/sql/profile-filter-queries.sql with actual execution plans in SSMS against the configured QC_DB on a stable test workload; compare individual statement CPU/elapsed and logical reads with browser TTFB. The script is read-only; it does not enable/drop/create indexes. Do not clear production caches. Repeat the same browser navigation before/after and compare all three ordered dropdown option lists, including placeholders, empty values and case/collation-sensitive values. Test all combinations of package/device/location filters and verify table rows and counts. Preserve the existing separate endpoints for compatibility. Only stage/deploy after successful build and measured verification.


## Phase 3 — Latest MRACS status procedure candidate

Baseline 27f241aaf791e4567e1e8476c330be8393342970 (PR #37 merged). The [latest comment](https://github.com/juanskieee/MRACS/issues/2#issuecomment-7454947724) contains lookup results but no CPU, IO or elapsed statistics. No measured Phase 2 speedup yet. The [earlier procedure definition and inventory](https://github.com/juanskieee/MRACS/issues/2#issuecomment-7454840165) show three repeated latest-row CROSS APPLY statements and the existing IX_MRACS_FAST (lotnumber, dateadded DESC, id DESC). Verify the supplied procedure against actual OBJECT_DEFINITION before testing.

Candidate docs/sql/phase-3-latest-mracs-candidate.sql creates dbo.sp_GetLatestMRACSStatus_Phase3 alongside the original in an approved test database. It evaluates the existing latest-record rule once, stores eligible ID/date/filter flag rows temporarily, reuses them for both exact counts and the page, then retrieves the original full projection and eleven CASE expressions. Static comparison confirms identical parameters, latest-row lookup, eligibility and optional predicates, required-form lookup and projection. Preserves latest selection before eligibility, NULL lot handling, NVARCHAR parameter widths and wildcard semantics. No permanent table, index changes, cache, new hints, application routing or live procedure replacement.

Caveats: no SQL Server execution or measured speedup yet. Tempdb materialization may cost more on selective searches; SQL Server may already optimize repeated work. Original date-only page ordering can return different rows at tied boundaries; unordered required-form TOP 1 may select different duplicates under changed plans. Do not promote if expected page or status parity fails. No new isolation settings; concurrent updates can produce differences from the original multi-statement sequence. Compare on a stable snapshot and assess concurrent behavior separately. Keep all 24 projected fields.

Run docs/sql/phase-3-compare.sql with actual plans, then repeat warm measurements without plan capture. Compare all three result sets including empty pages, all 24 fields, 10/50/100 rows, later pages, searches, date/device/package/location and combined filters, NULLs, newest SHIPPING/non-MRANK cases, and tied dates/IDs. Check duplicate required forms. Compare logical reads including tempdb, CPU and elapsed time. Keep the exact original definition for rollback. Promotion is a separate reviewed step after measured improvement and result parity. Application continues using the original procedure. Candidate may be dropped from test DB after review.
