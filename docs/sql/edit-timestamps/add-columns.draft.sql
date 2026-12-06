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
-- Stop rather than overwrite or reinterpret an existing column.
IF EXISTS (SELECT 1 FROM sys.columns WHERE object_id = OBJECT_ID(N'dbo.MRACS_data')
    AND name IN (N'png_dateupdated', N'ong_dateupdated', N'ft_a1_dateupdated', N'ft_a2_dateupdated', N'ft_a3_dateupdated', N'ft_a4_dateupdated', N'ft_a5_dateupdated', N'tp_dateupdated', N'tp_dateupdated1', N'tpm_dateupdated', N'lot_dateupdated', N'qty_dateupdated'))
   OR COL_LENGTH(N'dbo.MRACS_required_forms', N'flow_dateupdated') IS NOT NULL
    THROW 50003, 'A proposed timestamp column already exists. Review first.', 1;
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
