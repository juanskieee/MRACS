-- Phase 2: read-only compatibility review; run in QC_DB.
-- Inspect actual SQL definitions, not only dependency names.
SELECT DB_NAME() AS DatabaseName;
SELECT DISTINCT SCHEMA_NAME(o.schema_id) AS SchemaName, o.name, o.type_desc,
       m.definition
FROM sys.objects o
JOIN sys.sql_modules m ON m.object_id = o.object_id
WHERE o.object_id IN (
    SELECT d.referencing_id FROM sys.sql_expression_dependencies d
    WHERE d.referenced_id IN (OBJECT_ID(N'dbo.MRACS_data'), OBJECT_ID(N'dbo.MRACS_required_forms'))
)
OR o.name IN (N'sp_INSERT_LOT_MRACS', N'sp_INSERT_REQUIRED_FORMS_MRACS')
ORDER BY SchemaName, o.name, o.type_desc;

-- Confirm original columns and candidate removal; metadata only.
SELECT OBJECT_NAME(c.object_id) AS TableName, COUNT(*) AS ColumnCount
FROM sys.columns c
WHERE c.object_id IN (OBJECT_ID(N'dbo.MRACS_data'), OBJECT_ID(N'dbo.MRACS_required_forms'))
GROUP BY c.object_id;
SELECT name FROM sys.procedures
WHERE schema_id = SCHEMA_ID(N'dbo') AND name LIKE N'sp_GetLatestMRACSStatus%';
