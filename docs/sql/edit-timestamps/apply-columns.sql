-- Phase 2: PRODUCTION MIGRATION — do not run until all release gates are met.
-- Run the entire file as one batch in a dedicated SSMS session with QC_DB selected.
-- Confirm a verified backup, successful restored-copy migration/rollback,
-- reviewed dependencies and inserts, and published/tested compatible export code.
-- DBA must approve maintenance window. Change 0 to 1 ONLY when all are confirmed.
DECLARE @AllReleaseGatesConfirmed bit = 0;
IF @AllReleaseGatesConfirmed <> 1 OR DB_NAME() <> N'QC_DB'
    THROW 50001, 'Stop: confirm all release gates and select QC_DB.', 1;
IF @@TRANCOUNT <> 0
    THROW 50002, 'Use a fresh session without an open transaction.', 1;
IF OBJECT_ID(N'dbo.MRACS_data', N'U') IS NULL
   OR OBJECT_ID(N'dbo.MRACS_required_forms', N'U') IS NULL
    THROW 50003, 'Expected tables not found.', 1;
IF (SELECT COUNT(*) FROM sys.columns WHERE object_id = OBJECT_ID(N'dbo.MRACS_data')) <> 216
   OR (SELECT COUNT(*) FROM sys.columns WHERE object_id = OBJECT_ID(N'dbo.MRACS_required_forms')) <> 12
    THROW 50004, 'Schema has changed or migration already applied. Review first.', 1;
IF EXISTS (SELECT 1 FROM sys.columns WHERE object_id = OBJECT_ID(N'dbo.MRACS_data') AND name IN (N'png_dateupdated', N'ong_dateupdated', N'ft_a1_dateupdated', N'ft_a2_dateupdated', N'ft_a3_dateupdated', N'ft_a4_dateupdated', N'ft_a5_dateupdated', N'tp_dateupdated', N'tp_dateupdated1', N'tpm_dateupdated', N'lot_dateupdated', N'qty_dateupdated'))
   OR COL_LENGTH(N'dbo.MRACS_required_forms', N'flow_dateupdated') IS NOT NULL
    THROW 50005, 'A timestamp column already exists. Review first.', 1;

SET XACT_ABORT ON;
-- Avoid waiting indefinitely for schema locks on a busy production database.
SET LOCK_TIMEOUT 5000;
BEGIN TRY
    BEGIN TRANSACTION;
    -- Nullable, no default: never fabricate historical save dates.
    ALTER TABLE dbo.MRACS_data ADD
        png_dateupdated DATETIME NULL,
        ong_dateupdated DATETIME NULL,
        ft_a1_dateupdated DATETIME NULL,
        ft_a2_dateupdated DATETIME NULL,
        ft_a3_dateupdated DATETIME NULL,
        ft_a4_dateupdated DATETIME NULL,
        ft_a5_dateupdated DATETIME NULL,
        tp_dateupdated DATETIME NULL,
        tp_dateupdated1 DATETIME NULL,
        tpm_dateupdated DATETIME NULL,
        lot_dateupdated DATETIME NULL,
        qty_dateupdated DATETIME NULL;
    ALTER TABLE dbo.MRACS_required_forms ADD flow_dateupdated DATETIME NULL;
    COMMIT TRANSACTION;
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
    THROW;
END CATCH;

-- Metadata only; no historical row backfill.
-- Read-only after migration. Expected: 13 rows, all datetime / nullable / no default.
SELECT OBJECT_NAME(c.object_id) AS TableName, c.name AS ColumnName,
       TYPE_NAME(c.user_type_id) AS DataType, c.is_nullable,
       c.default_object_id
FROM sys.columns c
WHERE (c.object_id = OBJECT_ID(N'dbo.MRACS_data') AND c.name IN (N'png_dateupdated', N'ong_dateupdated', N'ft_a1_dateupdated', N'ft_a2_dateupdated', N'ft_a3_dateupdated', N'ft_a4_dateupdated', N'ft_a5_dateupdated', N'tp_dateupdated', N'tp_dateupdated1', N'tpm_dateupdated', N'lot_dateupdated', N'qty_dateupdated'))
   OR (c.object_id = OBJECT_ID(N'dbo.MRACS_required_forms') AND c.name = N'flow_dateupdated')
ORDER BY TableName, c.column_id;
SELECT OBJECT_NAME(c.object_id) AS TableName, COUNT(*) AS ColumnCount
FROM sys.columns c
WHERE c.object_id IN (OBJECT_ID(N'dbo.MRACS_data'), OBJECT_ID(N'dbo.MRACS_required_forms'))
GROUP BY c.object_id;
