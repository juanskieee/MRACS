-- PHASE 2: TEST INSTANCE ONLY. Read-only aggregate baseline; may scan large tables.
-- Never run on the production server. Use a fresh SSMS window on an isolated restore.
-- Replace the sentinel with the exact @@SERVERNAME from the verified test instance.
SET NOCOUNT ON;
SET LOCK_TIMEOUT 3000;
SET DEADLOCK_PRIORITY LOW;

DECLARE @ExpectedTestServer sysname = N'REPLACE_WITH_VERIFIED_TEST_SERVER';
DECLARE @ActualServer sysname = CONVERT(sysname, SERVERPROPERTY('ServerName'));

IF @ExpectedTestServer = N'REPLACE_WITH_VERIFIED_TEST_SERVER'
   OR @ActualServer IS NULL
   OR @ActualServer <> @ExpectedTestServer
   OR @@SERVERNAME IS NULL
   OR @@SERVERNAME <> @ExpectedTestServer
   OR UPPER(@ActualServer) = N'AIM-QC-DB'
   OR UPPER(@@SERVERNAME) = N'AIM-QC-DB'
   OR UPPER(CONVERT(nvarchar(128), SERVERPROPERTY('MachineName'))) = N'AIM-QC-DB'
   OR UPPER(@ActualServer) LIKE N'AIM-QC-DB\%'
   OR DB_NAME() <> N'QC_DB'
    THROW 50010, 'STOP: verify isolated test server, exact server name, and QC_DB. Production is forbidden.', 1;

IF OBJECT_ID(N'dbo.MRACS_data', N'U') IS NULL
   OR OBJECT_ID(N'dbo.MRACS_required_forms', N'U') IS NULL
    THROW 50011, 'Expected test tables missing or not visible.', 1;

IF COL_LENGTH(N'dbo.MRACS_data', N'png_dateupdated') IS NOT NULL
   OR COL_LENGTH(N'dbo.MRACS_required_forms', N'flow_dateupdated') IS NOT NULL
    THROW 50012, 'Expected pre-migration baseline. Check whether timestamp migration already ran.', 1;

-- A name check is not a security boundary. DBA must independently verify network
-- isolation, connection target, login permissions, synonyms, external jobs and uploads.
SELECT @@SERVERNAME AS ServerName, @ActualServer AS ActualServer,
       SERVERPROPERTY('MachineName') AS MachineName, DB_NAME() AS DatabaseName,
       SERVERPROPERTY('ProductVersion') AS ProductVersion,
       SYSDATETIME() AS ServerLocalTime, SYSUTCDATETIME() AS UtcTime;

-- 1. Aggregate baseline: no lot numbers, employee identifiers or inspection data returned.
SELECT COUNT_BIG(*) AS TotalRows,
       COUNT_BIG(CASE WHEN lotnumber IS NULL THEN 1 END) AS NullLotNumbers,
       COUNT_BIG(CASE WHEN dateadded IS NULL THEN 1 END) AS NullDateAdded,
       COUNT_BIG(CASE WHEN last_update IS NULL THEN 1 END) AS NullMasterDate,
       COUNT_BIG(CASE WHEN deki_time_recorded IS NULL THEN 1 END) AS NullDekiRecorded
FROM dbo.MRACS_data;

SELECT COUNT_BIG(*) AS DuplicateLotGroups,
       COALESCE(SUM(RowCount), CONVERT(bigint, 0)) AS RowsInDuplicateGroups,
       COALESCE(MAX(RowCount), CONVERT(bigint, 0)) AS LargestGroup
FROM (
    SELECT lotnumber, COUNT_BIG(*) AS RowCount
    FROM dbo.MRACS_data
    WHERE lotnumber IS NOT NULL
    GROUP BY lotnumber
    HAVING COUNT_BIG(*) > 1
) AS d;

SELECT COUNT_BIG(*) AS DuplicateLotKeepGroups,
       COALESCE(SUM(RowCount), CONVERT(bigint, 0)) AS RowsInDuplicateGroups
FROM (
    SELECT lotnumber, deki_keepsampling, COUNT_BIG(*) AS RowCount
    FROM dbo.MRACS_data
    WHERE lotnumber IS NOT NULL
    GROUP BY lotnumber, deki_keepsampling
    HAVING COUNT_BIG(*) > 1
) AS d;

SELECT COUNT_BIG(*) AS DuplicateLotKeepStatusGroups,
       COALESCE(SUM(RowCount), CONVERT(bigint, 0)) AS RowsInDuplicateGroups
FROM (
    SELECT lotnumber, deki_keepsampling, status, COUNT_BIG(*) AS RowCount
    FROM dbo.MRACS_data
    WHERE lotnumber IS NOT NULL
    GROUP BY lotnumber, deki_keepsampling, status
    HAVING COUNT_BIG(*) > 1
) AS d;

SELECT COUNT_BIG(*) AS DuplicateRequiredFormGroups,
       COALESCE(SUM(RowCount), CONVERT(bigint, 0)) AS RowsInDuplicateGroups,
       COALESCE(MAX(RowCount), CONVERT(bigint, 0)) AS LargestGroup
FROM (
    SELECT lotnumber, COUNT_BIG(*) AS RowCount
    FROM dbo.MRACS_required_forms
    WHERE lotnumber IS NOT NULL
    GROUP BY lotnumber
    HAVING COUNT_BIG(*) > 1
) AS d;

-- 2. How often the latest-created dashboard row is not the most recently edited.
-- Same dateadded/id ordering as sp_GetLatestMRACSStatus; no row selection changes.
;WITH LotDates AS (
    SELECT lotnumber, last_update,
           ROW_NUMBER() OVER (PARTITION BY lotnumber ORDER BY dateadded DESC, id DESC) AS rn,
           MAX(last_update) OVER (PARTITION BY lotnumber) AS LotMaxUpdate
    FROM dbo.MRACS_data
    WHERE lotnumber IS NOT NULL
)
SELECT COUNT_BIG(*) AS Lots,
       COUNT_BIG(CASE WHEN LotMaxUpdate IS NOT NULL AND
           (last_update IS NULL OR last_update < LotMaxUpdate) THEN 1 END) AS LotsWithOlderDashboardDate
FROM LotDates
WHERE rn = 1;

-- 3. Required forms are stored independently; measure orphan lot groups on the clone.
SELECT COUNT_BIG(*) AS RequiredFormRowsWithoutLot
FROM dbo.MRACS_required_forms AS f
WHERE f.lotnumber IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM dbo.MRACS_data AS d WHERE d.lotnumber = f.lotnumber);

SELECT COUNT_BIG(*) AS LotRowsWithoutRequiredForms
FROM dbo.MRACS_data AS d
WHERE d.lotnumber IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM dbo.MRACS_required_forms AS f WHERE f.lotnumber = d.lotnumber);

-- 4. Confirm TP XSD signature without executing any procedure.
SELECT p.parameter_id, p.name AS ParameterName, TYPE_NAME(p.user_type_id) AS DataType
FROM sys.parameters AS p
WHERE p.object_id = OBJECT_ID(N'dbo.sp_UPDATE_TP_MRACS_XSD')
ORDER BY p.parameter_id;

-- Record results privately. Do not rerun scans on production. No writes in this script.
