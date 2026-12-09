-- Future cleanup of the archived December 9, 2026 synthetic test lot ONLY.
-- Evidence remains in mracs-data.tsv. Do not run until the owner/DBA approves.
-- First run with @ExecuteCleanup = 0. Review both lot names and the flow row.
-- Set @ConfirmedFlowId to the verified MRACS_required_forms.id from the preview,
-- then set @ExecuteCleanup = 1 and run the entire script during an approved window.
USE [QC_DB];
SET NOCOUNT ON;
SET XACT_ABORT ON;
SET LOCK_TIMEOUT 3000;

DECLARE @ExecuteCleanup bit = 0;
DECLARE @ConfirmedFlowId int = NULL;
DECLARE @Lot char(10) = 'TEST0NLY01';
DECLARE @OriginalLot char(10) = 'TSTSV00001';
DECLARE @Marker varchar(50) = 'MRACS_ANALYSIS_SAVE_TEST';

IF ISNULL(@@SERVERNAME, N'') <> N'AIM-QC-DB'
   OR ISNULL(CONVERT(sysname, SERVERPROPERTY('ServerName')), N'') <> N'AIM-QC-DB'
   OR DB_NAME() <> N'QC_DB'
    THROW 51000, 'Incorrect server or database.', 1;

IF @@TRANCOUNT <> 0
    THROW 51001, 'Use a fresh query window without an open transaction.', 1;

DECLARE @Expected TABLE (id int PRIMARY KEY, keepsampling varchar(50));
INSERT INTO @Expected VALUES
    (885374, 'PNASHI NG'), (885375, 'OS NG'),
    (885376, 'FT A1'), (885377, 'FT A2'), (885378, 'FT A3'),
    (885379, 'FT A4'), (885380, 'FT A5'),
    (885381, 'TP NG'), (885382, 'MECHA TP');

-- Preview: no data changes. The flow row may still use the original lot number.
SELECT D.id, D.lotnumber, D.deki_keepsampling, D.pkg,
       D.qrdata, D.deki_remarks, D.last_update
FROM dbo.MRACS_data AS D
WHERE D.lotnumber IN (@Lot, @OriginalLot)
   OR D.id IN (SELECT id FROM @Expected)
ORDER BY D.id;

SELECT *
FROM dbo.MRACS_required_forms
WHERE lotnumber IN (@Lot, @OriginalLot);

-- Check for unexpected shipping dependencies; do not remove them automatically.
SELECT id, lotnumber, isDeleted
FROM dbo.Shipping_PrioLot
WHERE lotnumber IN (@Lot, @OriginalLot);

IF @ExecuteCleanup = 0
    RETURN;

IF @ConfirmedFlowId IS NULL
    THROW 51002, 'Confirm the exact required-forms ID from the preview.', 1;

BEGIN TRY
    BEGIN TRANSACTION;

    -- Stop if either lot number has unexpected data or any archived row
    -- no longer matches the exact ID, keep-sampling value and test markers.
    IF (SELECT COUNT(*) FROM dbo.MRACS_data WITH (UPDLOCK, HOLDLOCK)
        WHERE lotnumber IN (@Lot, @OriginalLot)) <> 9
       OR (SELECT COUNT(*) FROM dbo.MRACS_data AS D WITH (UPDLOCK, HOLDLOCK)
           INNER JOIN @Expected AS E ON E.id = D.id
               AND E.keepsampling = D.deki_keepsampling
           WHERE D.lotnumber = @Lot
             AND D.pkg = 'TEST'
             AND D.qrdata = @Marker
             AND D.deki_remarks = @Marker) <> 9
        THROW 51003, 'Test data no longer matches the archived fixture; review manually.', 1;

    -- The archived output does not establish whether the required-forms
    -- lot number was renamed. Accept exactly one explicitly verified row.
    IF (SELECT COUNT(*) FROM dbo.MRACS_required_forms WITH (UPDLOCK, HOLDLOCK)
        WHERE lotnumber IN (@Lot, @OriginalLot)) <> 1
       OR NOT EXISTS
          (SELECT 1 FROM dbo.MRACS_required_forms WITH (UPDLOCK, HOLDLOCK)
           WHERE id = @ConfirmedFlowId AND lotnumber IN (@Lot, @OriginalLot))
        THROW 51004, 'Required-forms row is missing, ambiguous or not confirmed.', 1;

    IF EXISTS (SELECT 1 FROM dbo.Shipping_PrioLot WITH (UPDLOCK, HOLDLOCK)
               WHERE lotnumber IN (@Lot, @OriginalLot))
        THROW 51005, 'Unexpected shipping records exist; review dependencies.', 1;

    DELETE FROM dbo.MRACS_required_forms
    WHERE id = @ConfirmedFlowId AND lotnumber IN (@Lot, @OriginalLot);

    IF @@ROWCOUNT <> 1
        THROW 51006, 'Expected exactly one required-forms deletion.', 1;

    DELETE D
    FROM dbo.MRACS_data AS D
    INNER JOIN @Expected AS E ON E.id = D.id
        AND E.keepsampling = D.deki_keepsampling
    WHERE D.lotnumber = @Lot
      AND D.pkg = 'TEST'
      AND D.qrdata = @Marker
      AND D.deki_remarks = @Marker;

    IF @@ROWCOUNT <> 9
        THROW 51007, 'Expected exactly nine test record deletions.', 1;

    COMMIT TRANSACTION;

    SELECT 'Cleanup completed' AS Result,
           9 AS MRACS_data_rows_removed,
           1 AS Required_forms_rows_removed;
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
    THROW;
END CATCH;
