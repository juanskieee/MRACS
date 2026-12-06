-- Phase 1: READ ONLY. Run in QC_DB or a restored test copy selected in SSMS.
-- Confirm database identity and exact schema before preparing any live migration.
SELECT DB_NAME() AS DatabaseName, SERVERPROPERTY('ProductVersion') AS SqlVersion;

SELECT SCHEMA_NAME(t.schema_id) AS SchemaName, t.name AS TableName,
       c.column_id, c.name AS ColumnName, TYPE_NAME(c.user_type_id) AS DataType,
       c.max_length, c.is_nullable, dc.definition AS DefaultDefinition
FROM sys.tables t
JOIN sys.columns c ON c.object_id = t.object_id
LEFT JOIN sys.default_constraints dc ON dc.object_id = c.default_object_id
WHERE t.schema_id = SCHEMA_ID(N'dbo')
  AND t.name IN (N'MRACS_data', N'MRACS_required_forms')
ORDER BY t.name, c.column_id;

-- Export original definitions directly from SQL Server; preserve line breaks.
SELECT p.name, m.uses_ansi_nulls, m.uses_quoted_identifier,
       DATALENGTH(m.definition) AS DefinitionBytes, m.definition
FROM sys.procedures p
LEFT JOIN sys.sql_modules m ON m.object_id = p.object_id
WHERE p.schema_id = SCHEMA_ID(N'dbo')
  AND p.name IN (
    N'sp_UPDATE_PNASHING_MRACS_DEKI_VIS',
    N'sp_UPDATE_PNASHING_MRACS_XSD',
    N'sp_UPDATE_OSNG_MRACS_DEKI_VIS',
    N'sp_UPDATE_OSNG_MRACS_XSD',
    N'sp_UPDATE_FT_A1_MRACS_DEKI_VIS',
    N'sp_UPDATE_FT_A1_MRACS_XSD',
    N'sp_UPDATE_FT_A2_MRACS_DEKI_VIS',
    N'sp_UPDATE_FT_A2_MRACS_XSD',
    N'sp_UPDATE_FT_A3_MRACS_DEKI_VIS',
    N'sp_UPDATE_FT_A3_MRACS_XSD',
    N'sp_UPDATE_FT_A4_MRACS_DEKI_VIS',
    N'sp_UPDATE_FT_A4_MRACS_XSD',
    N'sp_UPDATE_FT_A5_MRACS_DEKI_VIS',
    N'sp_UPDATE_FT_A5_MRACS_XSD',
    N'sp_UPDATE_TP_MRACS_DEKI_VIS',
    N'sp_UPDATE_TP_MRACS_XSD',
    N'sp_UPDATE_TP1_MRACS_DEKI_VIS',
    N'sp_UPDATE_TPM_MRACS_DEKI_VIS',
    N'sp_UPDATE_LOT_MRACS',
    N'sp_UPDATE_MRACS_required_forms1',
    N'sp_UPDATE_REQUIRED_FORMS_MRACS'
  )
ORDER BY p.name;

-- Verify parameter contracts, especially the TP procedure shared by two save paths.
SELECT p.name AS ProcedureName, a.parameter_id, a.name AS ParameterName,
       TYPE_NAME(a.user_type_id) AS DataType, a.max_length, a.is_output
FROM sys.procedures p
JOIN sys.parameters a ON a.object_id = p.object_id
WHERE p.schema_id = SCHEMA_ID(N'dbo')
  AND p.name IN (
    N'sp_UPDATE_PNASHING_MRACS_DEKI_VIS',
    N'sp_UPDATE_PNASHING_MRACS_XSD',
    N'sp_UPDATE_OSNG_MRACS_DEKI_VIS',
    N'sp_UPDATE_OSNG_MRACS_XSD',
    N'sp_UPDATE_FT_A1_MRACS_DEKI_VIS',
    N'sp_UPDATE_FT_A1_MRACS_XSD',
    N'sp_UPDATE_FT_A2_MRACS_DEKI_VIS',
    N'sp_UPDATE_FT_A2_MRACS_XSD',
    N'sp_UPDATE_FT_A3_MRACS_DEKI_VIS',
    N'sp_UPDATE_FT_A3_MRACS_XSD',
    N'sp_UPDATE_FT_A4_MRACS_DEKI_VIS',
    N'sp_UPDATE_FT_A4_MRACS_XSD',
    N'sp_UPDATE_FT_A5_MRACS_DEKI_VIS',
    N'sp_UPDATE_FT_A5_MRACS_XSD',
    N'sp_UPDATE_TP_MRACS_DEKI_VIS',
    N'sp_UPDATE_TP_MRACS_XSD',
    N'sp_UPDATE_TP1_MRACS_DEKI_VIS',
    N'sp_UPDATE_TPM_MRACS_DEKI_VIS',
    N'sp_UPDATE_LOT_MRACS',
    N'sp_UPDATE_MRACS_required_forms1',
    N'sp_UPDATE_REQUIRED_FORMS_MRACS'
  )
ORDER BY p.name, a.parameter_id;

-- Inspect triggers that might alter timestamps or depend on the table layout.
SELECT OBJECT_NAME(t.parent_id) AS TableName, t.name AS TriggerName,
       t.is_disabled, OBJECT_DEFINITION(t.object_id) AS Definition
FROM sys.triggers t
WHERE t.parent_id IN (OBJECT_ID(N'dbo.MRACS_data'), OBJECT_ID(N'dbo.MRACS_required_forms'));

-- Check known database objects that use the affected tables (review SELECT * consumers).
SELECT DISTINCT OBJECT_SCHEMA_NAME(d.referencing_id) AS SchemaName,
       OBJECT_NAME(d.referencing_id) AS ObjectName
FROM sys.sql_expression_dependencies d
WHERE d.referenced_id IN (OBJECT_ID(N'dbo.MRACS_data'), OBJECT_ID(N'dbo.MRACS_required_forms'))
ORDER BY SchemaName, ObjectName;
