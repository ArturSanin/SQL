/*
	==================== Description ====================
	Retrieves dependency information for user-defined database 
	objects using sys.sql_dependencies. Includes details about 
	referencing objects, referenced entities, their types, 
	schemas, names, definitions, and column-level references. 
	Supports database-level DDL triggers as referencing objects 
	and resolves referenced objects, user-defined types, 
	XML schema collections, and partition functions according 
	to their reference class.
*/

SELECT
	[sd].[object_id] AS [ObjectId],
	CASE
		WHEN [o].[object_id] IS NOT NULL
			THEN [o].[type_desc]
		-- For database-level DDL triggers.
		WHEN [trg].[object_id] IS NOT NULL AND [trg].[parent_id] = 0
			THEN [trg].[type_desc]
		ELSE
			NULL
	END AS [ObjectType],
	CASE
		WHEN [o].[object_id] IS NOT NULL
			THEN OBJECT_SCHEMA_NAME([sd].[object_id]) 
		ELSE
			NULL
	END AS [ObjectSchema],
	CASE
		WHEN [o].[object_id] IS NOT NULL
			THEN OBJECT_NAME([sd].[object_id])
		-- For database-level DDL triggers.
		WHEN [trg].[object_id] IS NOT NULL AND [trg].[parent_id] = 0
			THEN [trg].[name]
		ELSE
			NULL
	END AS [ObjectName],
	OBJECT_DEFINITION([sd].[object_id]) AS [ObjectDefinition],
	[sd].[column_id] AS [ColumnId],
	COL_NAME([sd].[object_id], [sd].[column_id]) AS [ColumnName],
	[sd].[class_desc] AS [ReferenceClass],
	[sd].[referenced_major_id] AS [ReferencedMajorId],
	CASE
		WHEN [sd].[class] IN (0, 1)
			THEN [oref].[type_desc]
		WHEN [sd].[class] = 2
			THEN N'TYPE'
		WHEN [sd].[class] = 3
			THEN N'XML_SCHEMA_COLLECTION'
		WHEN [sd].[class] = 4
			THEN N'PARTITION_FUNCTION'
	END AS [ReferencedMajorType],
	CASE
		WHEN [sd].[class] IN (0, 1)
			THEN OBJECT_SCHEMA_NAME([sd].[referenced_major_id]) 
		WHEN [sd].[class] = 2
			THEN SCHEMA_NAME([t].[schema_id])
		WHEN [sd].[class] = 3
			THEN SCHEMA_NAME([xsc].[schema_id])
		-- Partition functions are not associated with a schema.
		WHEN [sd].[class] = 4
			THEN NULL 
	END AS [ReferencedMajorSchema],
	CASE
		WHEN [sd].[class] IN (0, 1)
			THEN OBJECT_NAME([sd].[referenced_major_id]) 
		WHEN [sd].[class] = 2
			THEN [t].[name]
		WHEN [sd].[class] = 3
			THEN [xsc].[name]
		WHEN [sd].[class] = 4
			THEN [pf].[name]
	END AS [ReferencedMajorName],
	CASE
		WHEN [sd].[class] IN (0, 1)
			THEN OBJECT_DEFINITION([sd].[referenced_major_id]) 
		-- Types, XML schema collections, and partition functions do not have definitions in SQL modules.
		ELSE
			NULL
	END AS [ReferencedMajorDefinition],
	[sd].[referenced_minor_id] AS [ReferencedColumnId],
	CASE
		WHEN [sd].[class] IN (0, 1)
			THEN COL_NAME([sd].[referenced_major_id], [sd].[referenced_minor_id]) 
		ELSE
			NULL
	END AS [ReferencedColumnName],
	[sd].[is_selected] AS [IsSelected],
	[sd].[is_updated] AS [IsUpdated],
	[sd].[is_select_all] AS [IsSelectAll]
FROM
	[sys].[sql_dependencies] [sd]
LEFT JOIN
	[sys].[objects] [o] ON [sd].[object_id] = [o].[object_id]
LEFT JOIN
	[sys].[triggers] [trg] ON [sd].[object_id] = [trg].[object_id]
LEFT JOIN
	[sys].[objects] [oref] ON [sd].[referenced_major_id] = [oref].[object_id]
LEFT JOIN
	[sys].[types] [t] ON [sd].[referenced_major_id] = [t].[user_type_id]
LEFT JOIN
	[sys].[xml_schema_collections] [xsc] ON [sd].[referenced_major_id] = [xsc].[xml_collection_id]
LEFT JOIN
	[sys].[partition_functions] [pf] ON [sd].[referenced_major_id] = [pf].[function_id]
WHERE
	([o].[is_ms_shipped] = 0 OR [trg].[is_ms_shipped] = 0);