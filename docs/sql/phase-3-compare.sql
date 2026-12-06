-- Run in the approved test database after creating the candidate.
-- Read-only workload. Do not clear caches. Include Actual Execution Plan
-- (Ctrl+M) for plan analysis, then disable it for elapsed-time measurements.
SET NOCOUNT ON;
-- Existing TOP 1 required-form selection has no ORDER BY.
SELECT COUNT(*) AS DuplicateRequiredFormLotGroups
FROM (
    SELECT lotnumber FROM dbo.MRACS_required_forms
    WHERE lotnumber IS NOT NULL
    GROUP BY lotnumber HAVING COUNT(*) > 1
) AS Duplicates;

-- Warm both procedures.
EXEC dbo.sp_GetLatestMRACSStatus @Start = 0, @Length = 10;
EXEC dbo.sp_GetLatestMRACSStatus_Phase3 @Start = 0, @Length = 10;
SET STATISTICS IO ON;
SET STATISTICS TIME ON;
PRINT 'Original default';
EXEC dbo.sp_GetLatestMRACSStatus @Start = 0, @Length = 10;
PRINT 'Candidate default';
EXEC dbo.sp_GetLatestMRACSStatus_Phase3 @Start = 0, @Length = 10;
PRINT 'Original page 2';
EXEC dbo.sp_GetLatestMRACSStatus @Start = 10, @Length = 10;
PRINT 'Candidate page 2';
EXEC dbo.sp_GetLatestMRACSStatus_Phase3 @Start = 10, @Length = 10;
PRINT 'Original 100 rows';
EXEC dbo.sp_GetLatestMRACSStatus @Start = 0, @Length = 100;
PRINT 'Candidate 100 rows';
EXEC dbo.sp_GetLatestMRACSStatus_Phase3 @Start = 0, @Length = 100;
PRINT 'Original no-match search';
EXEC dbo.sp_GetLatestMRACSStatus @Start = 0, @Length = 10, @Search = N'__MRACS_PHASE3_NO_MATCH__';
PRINT 'Candidate no-match search';
EXEC dbo.sp_GetLatestMRACSStatus_Phase3 @Start = 0, @Length = 10, @Search = N'__MRACS_PHASE3_NO_MATCH__';
SET STATISTICS IO OFF;
SET STATISTICS TIME OFF;
GO
-- Repeat 10 times, alternating order, on a stable snapshot.
-- Repeat with identical real representative search/package/device/location/date
-- parameters. Verify the no-match sample is absent. Compare both counts,
-- all 24 page columns, exact field values, NULLs and ordered rows.
-- Record median elapsed time, CPU and logical reads including tempdb.
-- Share redacted timing/count results rather than proprietary rows.
