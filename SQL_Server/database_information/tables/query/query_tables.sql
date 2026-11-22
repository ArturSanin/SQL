USE [DatabaseName];
GO

SELECT
	[t].[name] AS [TableName], 
	[t].[object_id] AS [ObjectId],
	SCHEMA_NAME([t].[schema_id]) AS [SchemaName], 
	[t].[type_desc] AS [TypeDesc], 
	[t].[create_date] AS [CreateDate], 
	[t].[modify_date] AS [ModifyDate], 
	[ep].[value] AS [TableDescription]
FROM
	[sys].[tables] [t]
LEFT JOIN
	[sys].[extended_properties] [ep] ON [ep].[class] = 1 AND [ep].[minor_id] = 0 AND [ep].[name] = N'MS_Description' AND [t].[object_id] = [ep].[major_id];