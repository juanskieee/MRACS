-- Read-only metadata inventory. Run in the actual configured QC_DB connection.
-- No schema/data changes. Do not publish connection strings or proprietary SQL definitions.
USE [QC_DB];
GO

-- Object types matter: a view requires reviewing its underlying tables before indexing.
SELECT s.name AS schema_name, o.name AS object_name, o.type_desc
FROM sys.objects AS o
JOIN sys.schemas AS s ON s.schema_id = o.schema_id
WHERE o.name IN ('MRACS_data', 'MRACS_Done_LOTS', 'MRACS_Summary',
                 'MRACS_pkg_tbl', 'Shipping_PrioLot', 'sp_GetLatestMRACSStatus')
ORDER BY s.name, o.name;
GO

-- Column data types, lengths and nullability for parameter/index decisions.
SELECT s.name AS schema_name, o.name AS object_name, c.column_id,
       c.name AS column_name, t.name AS data_type,
       c.max_length, c.precision, c.scale, c.is_nullable
FROM sys.objects AS o
JOIN sys.schemas AS s ON s.schema_id = o.schema_id
JOIN sys.columns AS c ON c.object_id = o.object_id
JOIN sys.types AS t ON t.user_type_id = c.user_type_id
WHERE o.name IN ('MRACS_data', 'MRACS_Done_LOTS', 'MRACS_Summary',
                 'MRACS_pkg_tbl', 'Shipping_PrioLot')
ORDER BY s.name, o.name, c.column_id;
GO

-- Existing index keys, included columns and filters; avoid duplicate indexes.
SELECT s.name AS schema_name, o.name AS object_name, i.name AS index_name,
       i.type_desc, i.is_unique, i.is_disabled, i.has_filter, i.filter_definition,
       ic.key_ordinal, ic.is_included_column, ic.is_descending_key,
       c.name AS column_name
FROM sys.objects AS o
JOIN sys.schemas AS s ON s.schema_id = o.schema_id
JOIN sys.indexes AS i ON i.object_id = o.object_id
LEFT JOIN sys.index_columns AS ic ON ic.object_id = i.object_id AND ic.index_id = i.index_id
LEFT JOIN sys.columns AS c ON c.object_id = ic.object_id AND c.column_id = ic.column_id
WHERE o.name IN ('MRACS_data', 'MRACS_Done_LOTS', 'MRACS_Summary',
                 'MRACS_pkg_tbl', 'Shipping_PrioLot')
ORDER BY s.name, o.name, i.index_id, ic.key_ordinal, ic.index_column_id;
GO

-- Approximate row counts from metadata; not a substitute for the application's exact counts.
SELECT s.name AS schema_name, o.name AS object_name, SUM(p.rows) AS approximate_rows
FROM sys.objects AS o
JOIN sys.schemas AS s ON s.schema_id = o.schema_id
JOIN sys.partitions AS p ON p.object_id = o.object_id
WHERE o.name IN ('MRACS_data', 'MRACS_Done_LOTS', 'MRACS_Summary',
                 'MRACS_pkg_tbl', 'Shipping_PrioLot')
  AND p.index_id IN (0, 1)
GROUP BY s.name, o.name
ORDER BY s.name, o.name;
GO

-- Review definitions locally (requires VIEW DEFINITION permission). If an object
-- is a view, inspect its underlying tables and their indexes using the same queries.
SELECT s.name AS schema_name, o.name AS object_name, m.definition
FROM sys.objects AS o
JOIN sys.schemas AS s ON s.schema_id = o.schema_id
LEFT JOIN sys.sql_modules AS m ON m.object_id = o.object_id
WHERE o.name IN ('MRACS_Done_LOTS', 'MRACS_Summary', 'sp_GetLatestMRACSStatus');
GO

-- Optional: repeat the metadata inventory for MachineKarte_MCD on the
-- configured eMaintenance database/server. Do not assume the same connection.
