# Filter loading optimization and measurement

Source: [OFFICIAL CHAT request](https://github.com/juanskieee/MRACS/issues/2#issuecomment-7472500533). Baseline main 876d897. User reported about 1.28 s Waiting for server response; no historical per-stage timing was captured, so its exact breakdown is unknown. No database DDL, stored procedure, index, export, or lot workflow changes.

## Changes

- Normal dashboard initialization: 3 HTTP POSTs to 1, 3 connection opens to 1, 3 sequential SELECTs remain. DISTINCT replaces the two non-aggregate GROUP BY clauses; sources, ordering, NULL predicates, and NOLOCK usage stay the same. Do not infer 3x speed from request count.
- Keep existing GetPackages/GetDevices/GetLocations JSON-string contracts and original SQL for compatibility and measurement. GetFilters returns the three named arrays in a JSON string within the existing ASP.NET d wrapper. No extra benchmark requests on page initialization.
- Render dropdowns using native Option serialization for safe escaping, one .html() assignment per select, same All labels/order, no change-event trigger. Normal load remains once per rank tab initialization. On failure the combined request leaves existing choices unchanged and logs the HTTP status; page reload retries. Unlike independent requests, a single SQL failure means no partial combined payload; deliberate atomic response, no automatic request storm.
- Server-Timing header includes connection, each SQL query plus result reading, explicit Json.NET json serialization and method duration (milliseconds). The outer ASP.NET JSON wrapper is serialized after method return; json is NOT the full HTTP serialization cost. BeginRequest/EndRequest measures managed request duration (includes wrapper and pipeline, excludes network/IIS work outside these events); request metric is appended if headers are still mutable, otherwise standard Trace logs still contain it. Trace output visibility depends on configured listeners; browser headers are primary, IIS time-taken is complementary. No credentials, SQL values, or personal data logged. Browser console shows parse/render/total including AJAX overhead, not whole page load. Do not subtract overlapping durations as if additive.

## Measure on identical workload

1. Before deployment, capture old build in Chrome/Edge DevTools Network with Disable cache checked; reload, activate same tab, collect three filter requests' waiting/total and earliest request start to last response end, plus time from navigation to all three dropdowns ready. Record row/option counts and page load/DOMContentLoaded separately. Warm up once, then record at least five runs and compare medians (also report cold start separately). Do not sum parallel request durations as page latency. Preserve same DB, account, browser, network and workload.
2. Build Release and publish with existing protected profile. Ctrl+F5; confirm only GetFilters is called, response 200, all options and special characters work, filters still affect table, reload/cancel/edit/export/Chigiri unchanged. Capture the same measurements. Inspect Network > GetFilters > Headers > Server-Timing and browser console MRACS filters. If request header absent, use IIS time-taken and trace listener if available.
3. For instrumented legacy comparison and value parity after deploy, paste this in the dashboard browser console **only for manual testing** (one warmup, then repeat 5 runs; it issues extra read-only requests, not part of initialization). It preserves legacy concurrency and includes browser request/parse time; this is not a real old-build page load, which requires step 1.

```js
(async () => {
    async function read(name) {
        const start = performance.now();
        const response = await fetch("../Loads/loadalldata.aspx/" + name, {
            method: "POST",
            headers: {"Content-Type": "application/json; charset=utf-8"},
            body: "{}"
        });
        if (!response.ok) throw new Error(name + " HTTP " + response.status);
        const values = JSON.parse((await response.json()).d);
        return {values, ms: performance.now() - start, timing: response.headers.get("Server-Timing")};
    }

    let start = performance.now();
    const old = await Promise.all(["GetPackages", "GetDevices", "GetLocations"].map(read));
    const oldWall = performance.now() - start;
    const current = await read("GetFilters");
    const keys = ["Packages", "Devices", "Locations"];
    console.table(old.map((x, i) => ({endpoint: keys[i], count: x.values.length,
        ms: x.ms, server: x.timing,
        equal: JSON.stringify(x.values) === JSON.stringify(current.values[keys[i]])})));
    console.log({legacyWallMs: oldWall, combinedMs: current.ms, combinedServer: current.timing});
})();
```

Repeat with alternating test order if possible, keep current data stable (concurrent writes may cause parity differences). Check actual page load and browser waterfall separately.

| Metric | Before | After |
|---|---:|---:|
| Normal filter requests | 3 | 1 (code: 66.7% fewer) |
| Connection opens | 3 | 1 |
| SQL statements | 3 | 3 |
| Reported historical waiting | ~1.28 s | Pending measurement |
| Managed server request / method / SQL / serialization | Measure instrumented baseline | Pending |
| All dropdowns ready / page load | Measure old build | Pending |

SQL itself may still be the bottleneck under real IIS conditions, and pooled connections may open quickly. Do not claim measured speedup until real results are posted. No SQL scripts need to be executed.

## Build and regression

- `git sync` after merge; Release rebuild in Visual Studio Developer PowerShell, or `msbuild MRACS.sln /t:Rebuild /p:Configuration=Release`.
- Check all three values match, default All option, quotes/ampersands render as literal text, select and clear filters, rank tab reentry, no filter change regression, legacy endpoints, failure/reload behavior and protected publication. Confirm actual network timing. No Windows build or live SQL executed by ChatGPT.
