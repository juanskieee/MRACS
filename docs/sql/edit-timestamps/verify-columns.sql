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
