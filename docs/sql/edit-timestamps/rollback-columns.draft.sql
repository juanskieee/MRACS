-- DRAFT ONLY: do not run against production in Phase 1.
-- Select a restored test database in SSMS. Set both values only after review.
DECLARE @ApprovedTestDatabase sysname = N'';
DECLARE @Confirmed bit = 0;
IF @Confirmed <> 1 OR @ApprovedTestDatabase = N''
   OR DB_NAME() <> @ApprovedTestDatabase OR DB_NAME() = N'QC_DB'
    THROW 50001, 'Draft: select and explicitly approve a non-production test database.', 1;
IF OBJECT_ID(N'dbo.MRACS_data', N'U') IS NULL
   OR OBJECT_ID(N'dbo.MRACS_required_forms', N'U') IS NULL
    THROW 50002, 'Expected tables not found.', 1;
SET XACT_ABORT ON;
-- Use only after restoring the original application and procedure definitions.
-- Prefer keeping nullable columns if any new timestamp data must be retained.
-- Require the complete draft schema to avoid partial or ambiguous rollback.
IF (SELECT COUNT(*) FROM sys.columns WHERE object_id = OBJECT_ID(N'dbo.MRACS_data')
    AND name IN (N'png_dateupdated', N'ong_dateupdated', N'ft_a1_dateupdated', N'ft_a2_dateupdated', N'ft_a3_dateupdated', N'ft_a4_dateupdated', N'ft_a5_dateupdated', N'tp_dateupdated', N'tp_dateupdated1', N'tpm_dateupdated', N'lot_dateupdated', N'qty_dateupdated')) <> 12
   OR COL_LENGTH(N'dbo.MRACS_required_forms', N'flow_dateupdated') IS NULL
    THROW 50003, 'Expected draft schema not found. Review manually.', 1;
BEGIN TRY
    BEGIN TRANSACTION;
    -- Lock during the test-only check/drop so a concurrent save cannot be lost.
    -- Dynamic SQL avoids binding missing columns before the schema guard.
    EXEC sys.sp_executesql N'
        IF EXISTS (SELECT 1 FROM dbo.MRACS_data WITH (TABLOCKX, HOLDLOCK)
                   WHERE png_dateupdated IS NOT NULL OR ong_dateupdated IS NOT NULL OR ft_a1_dateupdated IS NOT NULL OR ft_a2_dateupdated IS NOT NULL OR ft_a3_dateupdated IS NOT NULL OR ft_a4_dateupdated IS NOT NULL OR ft_a5_dateupdated IS NOT NULL OR tp_dateupdated IS NOT NULL OR tp_dateupdated1 IS NOT NULL OR tpm_dateupdated IS NOT NULL OR lot_dateupdated IS NOT NULL OR qty_dateupdated IS NOT NULL)
           OR EXISTS (SELECT 1 FROM dbo.MRACS_required_forms WITH (TABLOCKX, HOLDLOCK)
                      WHERE flow_dateupdated IS NOT NULL)
            THROW 50004, ''Recorded timestamps exist. Preserve columns and data.'', 1;
        ALTER TABLE dbo.MRACS_data DROP COLUMN png_dateupdated, ong_dateupdated, ft_a1_dateupdated, ft_a2_dateupdated, ft_a3_dateupdated, ft_a4_dateupdated, ft_a5_dateupdated, tp_dateupdated, tp_dateupdated1, tpm_dateupdated, lot_dateupdated, qty_dateupdated;
        ALTER TABLE dbo.MRACS_required_forms DROP COLUMN flow_dateupdated;
    ';
    COMMIT TRANSACTION;
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
    THROW;
END CATCH;
