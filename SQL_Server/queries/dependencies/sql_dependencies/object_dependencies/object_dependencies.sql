/*
	==================== Description ====================
	Retrieves object dependency information for user-defined
	database objects using sys.sql_dependencies. Includes
	details about referencing and referenced objects, their
	types, schemas, names, definitions, and column-level
	references. Supports database-level DDL triggers as
	referencing objects. Only object and column references
	are included.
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
	[sd].[referenced_major_id] AS [ReferencedObjectId],
	[oref].[type_desc] AS [ReferencedObjectType],
	OBJECT_SCHEMA_NAME([sd].[referenced_major_id]) AS [ReferencedObjectSchema],
	OBJECT_NAME([sd].[referenced_major_id]) AS [ReferencedObjectName],
	OBJECT_DEFINITION([sd].[referenced_major_id]) AS [ReferencedObjectDefinition],
	[sd].[referenced_minor_id] AS [ReferencedColumnId],
	COL_NAME([sd].[referenced_major_id], [sd].[referenced_minor_id]) AS [ReferencedColumnName],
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
WHERE
	([o].[is_ms_shipped] = 0 OR [trg].[is_ms_shipped] = 0)
AND
	[sd].[class] IN (0, 1);