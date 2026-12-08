-- MRACS timestamp Phase 1: metadata-only inspection. Run in a fresh SSMS window.
-- Does not modify data, schema, procedures, or indexes. No table-data scans.
-- Do not execute Scripts/script.sql against an existing database.
SET NOCOUNT ON;
SET LOCK_TIMEOUT 3000;
SET DEADLOCK_PRIORITY LOW;

IF DB_NAME() <> N'QC_DB'
    THROW 50001, 'Select QC_DB explicitly in SSMS and verify the connected server.', 1;

IF OBJECT_ID(N'dbo.MRACS_data', N'U') IS NULL
   OR OBJECT_ID(N'dbo.MRACS_required_forms', N'U') IS NULL
    THROW 50002, 'Expected MRACS tables not visible. Verify database and permissions.', 1;

-- 1. Verify connection and metadata visibility. Do not share credentials.
SELECT @@SERVERNAME AS ServerName, DB_NAME() AS DatabaseName,
       SERVERPROPERTY('ProductVersion') AS ProductVersion,
       SYSDATETIME() AS ServerLocalTime, SYSUTCDATETIME() AS UtcTime,
       HAS_PERMS_BY_NAME(DB_NAME(), 'DATABASE', 'VIEW DEFINITION') AS CanViewDefinitions;

-- 2. All columns in the two core tables, including types and defaults.
SELECT OBJECT_NAME(c.object_id) AS TableName, c.column_id, c.name AS ColumnName,
       t.name AS DataType, c.max_length, c.precision, c.scale,
       c.is_nullable, c.is_identity, dc.definition AS DefaultDefinition
FROM sys.columns AS c
JOIN sys.types AS t ON c.user_type_id = t.user_type_id
LEFT JOIN sys.default_constraints AS dc ON c.default_object_id = dc.object_id
WHERE c.object_id IN (OBJECT_ID(N'dbo.MRACS_data'), OBJECT_ID(N'dbo.MRACS_required_forms'))
ORDER BY TableName, c.column_id;

-- 3. Proposed columns: expect Missing before migration. Existing columns require review.
SELECT v.TableName, v.ColumnName,
       CASE WHEN c.column_id IS NULL THEN 'Missing' ELSE 'Exists - review' END AS ColumnState,
       t.name AS ExistingType, c.scale, c.is_nullable
FROM (VALUES
    (N'MRACS_data', N'deki_dateupdated'),
    (N'MRACS_data', N'png_dateupdated'),
    (N'MRACS_data', N'ong_dateupdated'),
    (N'MRACS_data', N'ft_a1_dateupdated'),
    (N'MRACS_data', N'ft_a2_dateupdated'),
    (N'MRACS_data', N'ft_a3_dateupdated'),
    (N'MRACS_data', N'ft_a4_dateupdated'),
    (N'MRACS_data', N'ft_a5_dateupdated'),
    (N'MRACS_data', N'tp_dateupdated'),
    (N'MRACS_data', N'tp_dateupdated1'),
    (N'MRACS_data', N'tpm_dateupdated'),
    (N'MRACS_data', N'qty_dateupdated'),
    (N'MRACS_required_forms', N'flow_dateupdated')
) AS v(TableName, ColumnName)
LEFT JOIN sys.columns AS c
    ON c.object_id = OBJECT_ID(N'dbo.' + v.TableName) AND c.name = v.ColumnName
LEFT JOIN sys.types AS t ON t.user_type_id = c.user_type_id
ORDER BY v.TableName, v.ColumnName;

-- 4. Approximate row counts, without counting actual table rows.
SELECT OBJECT_NAME(p.object_id) AS TableName, SUM(p.rows) AS ApproximateRows
FROM sys.partitions AS p
WHERE p.object_id IN (OBJECT_ID(N'dbo.MRACS_data'), OBJECT_ID(N'dbo.MRACS_required_forms'))
  AND p.index_id IN (0, 1)
GROUP BY p.object_id;

-- 5. Existing indexes, keys and foreign keys; do not change them.
SELECT OBJECT_NAME(i.object_id) AS TableName, i.name AS IndexName, i.type_desc,
       i.is_primary_key, i.is_unique, i.is_disabled, i.has_filter, i.filter_definition,
       ic.key_ordinal, ic.is_included_column, ic.is_descending_key, c.name AS ColumnName
FROM sys.indexes AS i
JOIN sys.index_columns AS ic ON i.object_id = ic.object_id AND i.index_id = ic.index_id
JOIN sys.columns AS c ON c.object_id = ic.object_id AND c.column_id = ic.column_id
WHERE i.object_id IN (OBJECT_ID(N'dbo.MRACS_data'), OBJECT_ID(N'dbo.MRACS_required_forms'))
ORDER BY TableName, IndexName, ic.key_ordinal, ic.index_column_id;

SELECT fk.name AS ForeignKeyName, OBJECT_NAME(fk.parent_object_id) AS ParentTable,
       COL_NAME(fkc.parent_object_id, fkc.parent_column_id) AS ParentColumn,
       OBJECT_NAME(fk.referenced_object_id) AS ReferencedTable,
       COL_NAME(fkc.referenced_object_id, fkc.referenced_column_id) AS ReferencedColumn,
       fk.is_disabled, fk.is_not_trusted
FROM sys.foreign_keys AS fk
JOIN sys.foreign_key_columns AS fkc ON fkc.constraint_object_id = fk.object_id
WHERE fk.parent_object_id IN (OBJECT_ID(N'dbo.MRACS_data'), OBJECT_ID(N'dbo.MRACS_required_forms'))
   OR fk.referenced_object_id IN (OBJECT_ID(N'dbo.MRACS_data'), OBJECT_ID(N'dbo.MRACS_required_forms'));

-- 6. Module definitions and dependencies. Includes legacy procedures and views.
-- Static dependencies and text searches are not exhaustive (dynamic SQL/external callers).
SELECT SCHEMA_NAME(o.schema_id) AS SchemaName, o.name AS ObjectName, o.type_desc,
       m.uses_ansi_nulls, m.uses_quoted_identifier, m.definition
FROM sys.objects AS o
JOIN sys.sql_modules AS m ON m.object_id = o.object_id
WHERE o.name LIKE N'%MRACS%'
   OR m.definition LIKE N'%MRACS_data%'
   OR m.definition LIKE N'%MRACS_required_forms%'
ORDER BY o.type_desc, SchemaName, ObjectName;

SELECT SCHEMA_NAME(o.schema_id) AS SchemaName, o.name AS ProcedureName,
       p.parameter_id, p.name AS ParameterName, t.name AS DataType,
       p.max_length, p.precision, p.scale, p.is_output
FROM sys.procedures AS o
JOIN sys.parameters AS p ON p.object_id = o.object_id
JOIN sys.types AS t ON p.user_type_id = t.user_type_id
WHERE o.name LIKE N'%MRACS%'
ORDER BY SchemaName, ProcedureName, p.parameter_id;

SELECT OBJECT_SCHEMA_NAME(d.referencing_id) AS ReferencingSchema,
       OBJECT_NAME(d.referencing_id) AS ReferencingObject,
       d.referenced_server_name, d.referenced_database_name,
       d.referenced_schema_name, d.referenced_entity_name, d.is_ambiguous
FROM sys.sql_expression_dependencies AS d
WHERE d.referenced_id IN (OBJECT_ID(N'dbo.MRACS_data'), OBJECT_ID(N'dbo.MRACS_required_forms'))
   OR d.referenced_entity_name IN (N'MRACS_data', N'MRACS_required_forms')
ORDER BY ReferencingSchema, ReferencingObject;

SELECT OBJECT_NAME(tr.parent_id) AS TableName, tr.name AS TriggerName,
       tr.is_disabled, m.definition
FROM sys.triggers AS tr
LEFT JOIN sys.sql_modules AS m ON m.object_id = tr.object_id
WHERE tr.parent_id IN (OBJECT_ID(N'dbo.MRACS_data'), OBJECT_ID(N'dbo.MRACS_required_forms'));

-- 7. Synonyms may point outside the current DB. Review on test server before writes.
SELECT SCHEMA_NAME(schema_id) AS SchemaName, name AS SynonymName, base_object_name
FROM sys.synonyms
WHERE name LIKE N'%MRACS%' OR base_object_name LIKE N'%QC_DB%'
   OR base_object_name LIKE N'%MRACS%';

-- Close this query window when done; lock timeout/deadlock priority are session settings.
-- DBA must separately verify external applications, jobs, permissions, backups and restore.
