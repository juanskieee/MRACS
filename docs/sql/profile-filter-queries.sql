-- Phase 2: read-only SQL timing for the exact existing lookup statements.
-- Run with Include Actual Execution Plan in SSMS (Ctrl+M).
-- Use the configured QC_DB on an approved test workload. Do not clear caches.
USE [QC_DB];
GO
SET STATISTICS IO ON;
SET STATISTICS TIME ON;

-- Package list: compare reads, CPU and elapsed time.
SELECT pkg FROM [QC_DB].[dbo].[MRACS_pkg_tbl] WITH (NOLOCK)
WHERE pkg IS NOT NULL GROUP BY pkg ORDER BY pkg;

-- Device list: inspect whether IX_MRACS_data_device is used.
SELECT device FROM dbo.MRACS_data WITH (NOLOCK)
WHERE device IS NOT NULL GROUP BY device ORDER BY device;

-- Location list: the reported source has approximately 468 rows.
SELECT DISTINCT floor FROM [QC_DB].[dbo].[MRACS_pkg_tbl]
WHERE floor IS NOT NULL ORDER BY floor;

SET STATISTICS IO OFF;
SET STATISTICS TIME OFF;
GO
-- Record logical reads, CPU and elapsed time for each statement; repeat
-- after warm-up. Compare with browser Network waiting/TTFB and total time.
-- Do not share raw rows or execution plans publicly if they contain internal data.
