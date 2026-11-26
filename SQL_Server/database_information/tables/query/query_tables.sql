USE [DatabaseName];
GO

/* Table columns */
WITH [cteColumnDataTypes] AS (
	SELECT
		[c].[object_id] AS [ObjectId],
		[c].[column_id] AS [ColumnId],
		CASE
			-- System data types.
			WHEN [c].[system_type_id] = [c].[user_type_id] AND [c].[system_type_id] IN (34, 35, 36, 40, 48, 52, 56, 58, 59, 60, 61, 62, 98, 99, 104, 122, 127, 189)
				THEN TYPE_NAME([c].[system_type_id])
			WHEN [c].[system_type_id] = [c].[user_type_id] AND [c].[system_type_id] IN (41, 42, 43)
				THEN TYPE_NAME([c].[system_type_id]) + N'(' + CAST([c].[scale] AS nvarchar(128)) + N')'
			WHEN [c].[system_type_id] = [c].[user_type_id] AND [c].[system_type_id] IN (106, 108)
				THEN TYPE_NAME([c].[system_type_id]) + N'(' + CAST([c].[precision] AS nvarchar(128)) + N',' + CAST([c].[scale] AS nvarchar(128)) + N')'
			WHEN [c].[system_type_id] = [c].[user_type_id] AND [c].[system_type_id] IN (165, 167, 173, 175) AND [c].[max_length] <> -1
				THEN TYPE_NAME([c].[system_type_id]) + N'(' + CAST([c].[max_length] AS nvarchar(128)) + N')'
			WHEN [c].[system_type_id] = [c].[user_type_id] AND [c].[system_type_id] IN (231, 239) AND [c].[max_length] <> -1
				THEN TYPE_NAME([c].[system_type_id]) + N'(' + CAST([c].[max_length] / 2 AS nvarchar(128)) + N')'
			WHEN [c].[system_type_id] = [c].[user_type_id] AND [c].[system_type_id] IN (165, 167, 231) AND [c].[max_length] = -1
				THEN TYPE_NAME([c].[system_type_id]) + N'(max)'
			WHEN [c].[system_type_id] = [c].[user_type_id] AND [c].[system_type_id] IN (241)
				THEN N'XML(' + COALESCE((SELECT SCHEMA_NAME([xsc].[schema_id]) + N'.' + [xsc].[name] FROM [sys].[column_xml_schema_collection_usages] [cxscu] LEFT JOIN [sys].[xml_schema_collections] [xsc] ON [cxscu].[xml_collection_id] = [xsc].[xml_collection_id] WHERE [cxscu].[object_id] = [c].[object_id] AND [cxscu].[column_id] = [c].[column_id]), N'.') + N')'

			-- CLR-/Assembly-based data types.
			WHEN [c].[system_type_id] = 240
				THEN (SELECT [t].[name] FROM [sys].[types] [t] WHERE [c].[system_type_id] = [t].[system_type_id] AND [c].[user_type_id] = [t].[user_type_id]) 
			
			-- System Alias data types (sysname)
			WHEN [c].[system_type_id] = 231 AND [c].[user_type_id] = 256
				THEN N'sysname(nvarchar(128))'

			-- User-defined data types.
			WHEN [c].[system_type_id] <> [c].[user_type_id] AND [c].[system_type_id] IN (34, 35, 36, 40, 48, 52, 56, 58, 59, 60, 61, 62, 98, 99, 104, 122, 127, 189)
				THEN TYPE_NAME([c].[user_type_id]) + N'(' + TYPE_NAME([c].[system_type_id]) + N')'
			WHEN [c].[system_type_id] <> [c].[user_type_id] AND [c].[system_type_id] IN (41, 42, 43)
				THEN TYPE_NAME([c].[user_type_id]) + N'(' + TYPE_NAME([c].[system_type_id]) + N'(' + CAST([c].[scale] AS nvarchar(128)) + N')' + N')'
			WHEN [c].[system_type_id] <> [c].[user_type_id] AND [c].[system_type_id] IN (106, 108)
				THEN TYPE_NAME([c].[user_type_id]) + N'(' + TYPE_NAME([c].[system_type_id]) + N'(' + CAST([c].[precision] AS nvarchar(128)) + N',' + CAST([c].[scale] AS nvarchar(128)) + N')' + N')'
			WHEN [c].[system_type_id] <> [c].[user_type_id] AND [c].[system_type_id] IN (165, 167, 173, 175) AND [c].[max_length] <> -1
				THEN TYPE_NAME([c].[user_type_id]) + N'(' + TYPE_NAME([c].[system_type_id]) + N'(' + CAST([c].[max_length] AS nvarchar(128)) + N')' + N')'
			WHEN [c].[system_type_id] <> [c].[user_type_id] AND [c].[system_type_id] IN (231, 239) AND [c].[max_length] <> -1
				THEN TYPE_NAME([c].[user_type_id]) + N'(' + TYPE_NAME([c].[system_type_id]) + N'(' + CAST([c].[max_length] / 2 AS nvarchar(128)) + N')' + N')'
			WHEN [c].[system_type_id] <> [c].[user_type_id] AND [c].[system_type_id] IN (165, 167, 231) AND [c].[max_length] = -1
				THEN TYPE_NAME([c].[user_type_id]) + N'(' + TYPE_NAME([c].[system_type_id]) + N'(max)' + N')'
			WHEN [c].[system_type_id] <> [c].[user_type_id] AND [c].[system_type_id] IN (241)
				THEN TYPE_NAME([c].[user_type_id]) + N'(' + N'XML(' + COALESCE((SELECT SCHEMA_NAME([xsc].[schema_id]) + N'.' + [xsc].[name] FROM [sys].[column_xml_schema_collection_usages] [cxscu] LEFT JOIN [sys].[xml_schema_collections] [xsc] ON [cxscu].[xml_collection_id] = [xsc].[xml_collection_id] WHERE [cxscu].[object_id] = [c].[object_id] AND [cxscu].[column_id] = [c].[column_id]), N'.') + N')' + N')'
			END AS [DataType]
	FROM
		[sys].[all_columns] [c]
),

[cteTableColumns] AS (
	SELECT
		[t].[object_id] AS [ObjectId],
		(
			SELECT
				[c].[name] AS [ColumnName],
				[c].[column_id] AS [ColumnId],
				COLUMNPROPERTY([c].[object_id], [c].[name], N'ordinal') AS [OrdinalPosition],
				[cteCDT].[DataType],
				[ep].[value] AS [ColumnDescription],
				[c].[is_nullable] AS [IsNullable],
				[c].[is_computed] AS [IsComputed],
				[c].[is_hidden] AS [IsHidden],
				[c].[is_masked] AS [IsMasked]
			FROM
				[sys].[columns] [c]
			LEFT JOIN
				[sys].[extended_properties] [ep] ON [ep].[class] = 1 AND [ep].[name] = N'MS_Description' AND [c].[object_id] = [ep].[major_id] AND [c].[column_id] = [ep].[minor_id]
			LEFT JOIN
				[cteColumnDataTypes] [cteCDT] ON [c].[object_id] = [cteCDT].[ObjectId] AND [c].[column_id] = [cteCDT].[ColumnId]
			WHERE
				[c].[object_id] = [t].[object_id] 
			ORDER BY
				[OrdinalPosition] ASC
			FOR JSON PATH, INCLUDE_NULL_VALUES
		) AS [Columns]
	FROM 
		[sys].[tables] [t]
),

[cteColumnStats] AS (
	SELECT
		[c].[object_id] AS [ObjectId],
		COUNT(*) AS [TotalColumnCount],
		SUM(CASE WHEN [c].[is_computed] = 1 THEN 1 ELSE 0 END) AS [ComputedColumnsCount],
		SUM(CASE WHEN [c].[is_hidden] = 1 THEN 1 ELSE 0 END) AS [HiddenColumnsCount],
		SUM(CASE WHEN [c].[is_masked] = 1 THEN 1 ELSE 0 END) AS [MaskedColumnsCount]
	FROM
		[sys].[columns] [c]
	INNER JOIN
		[sys].[tables] [t] ON [c].[object_id] = [t].[object_id]
	GROUP BY
		[c].[object_id]
),

/* Row count */
[cteRowCount] AS (
	SELECT
		[object_id] AS [ObjectId],
		SUM([row_count]) AS [RowCount]
	FROM
		[sys].[dm_db_partition_stats]
	WHERE
		[index_id] IN (0, 1)
	GROUP BY
		[object_id]
),

/* Primary key */
[ctePrimaryKey] AS (
	SELECT
		[t].[object_id] AS [ObjectId],
		(
			SELECT
				[kc].[name] AS [PrimaryKeyConstraintName],
				[kc].[object_id] AS [PrimaryKeyConstraintObjectId],
				(
					SELECT
						[ic].[key_ordinal] AS [KeyOrdinal],
						COL_NAME([ic].[object_id], [ic].[column_id]) AS [ColumnName]
					FROM
						[sys].[index_columns] [ic]
					WHERE
						[ic].[object_id] = [kc].[parent_object_id]
					AND
						[ic].[index_id] = [kc].[unique_index_id]
					AND
						[ic].[key_ordinal] > 0
					ORDER BY
						[ic].[key_ordinal] ASC
					FOR JSON PATH, INCLUDE_NULL_VALUES
				) AS [PrimaryKeyColumns],
				[ep].[value] AS [PrimaryKeyDescription]
			FROM
				[sys].[key_constraints] [kc]
			LEFT JOIN
				[sys].[extended_properties] [ep] ON [ep].[class] = 1 AND [ep].[minor_id] = 0 AND [ep].[name] = N'MS_Description' AND [kc].[object_id] = [ep].[major_id]
			WHERE
				[kc].[parent_object_id] = [t].[object_id]
			AND
				[kc].[type] = N'PK'
			FOR JSON PATH, INCLUDE_NULL_VALUES
		) AS [PrimaryKey]
	FROM
		[sys].[tables] [t]
),

/* Unique contraint */
[cteUniqueContraint] AS (
	SELECT
		[t].[object_id] AS [ObjectId],
		(
			SELECT
				[kc].[name] AS [UniqueConstraintName],
				[kc].[object_id] AS [UniqueConstraintObjectId],
				(
					SELECT
						[ic].[key_ordinal] AS [KeyOrdinal],
						COL_NAME([ic].[object_id], [ic].[column_id]) AS [ColumnName]
					FROM
						[sys].[index_columns] [ic]
					WHERE
						[ic].[object_id] = [kc].[parent_object_id]
					AND
						[ic].[index_id] = [kc].[unique_index_id]
					AND
						[ic].[key_ordinal] > 0
					ORDER BY
						[ic].[key_ordinal] ASC
					FOR JSON PATH, INCLUDE_NULL_VALUES
				) AS [UniqueConstraintColumns],
				[ep].[value] AS [UniqueConstraintDescription]
			FROM
				[sys].[key_constraints] [kc]
			LEFT JOIN
				[sys].[extended_properties] [ep] ON [ep].[class] = 1 AND [ep].[minor_id] = 0 AND [ep].[name] = N'MS_Description' AND [kc].[object_id] = [ep].[major_id]
			WHERE
				[kc].[parent_object_id] = [t].[object_id]
			AND
				[kc].[type] = N'UQ'
			FOR JSON PATH, INCLUDE_NULL_VALUES
		) AS [UniqueConstraint]
	FROM
		[sys].[tables] [t]
),

/* Table indexes */
[cteIndexes] AS (
	SELECT
		[t].[object_id] AS [ObjectId],
		(
			SELECT
				[i].[name] AS [IndexName],
				[i].[index_id] AS [IndexId],
				(
					SELECT
						COL_NAME([ic].[object_id], [ic].[column_id]) AS [ColumnName],
						[ic].[key_ordinal] AS [IndexOrdinal]
					FROM
						[sys].[index_columns] [ic]
					WHERE
						[ic].[object_id] = [i].[object_id]
					AND
						[ic].[index_id] = [i].[index_id]
					AND
						[ic].[key_ordinal] > 0
					ORDER BY
						[ic].[key_ordinal] ASC
					FOR JSON PATH, INCLUDE_NULL_VALUES
				) AS [IndexColumns],
				(
					SELECT
						COL_NAME([ic].[object_id], [ic].[column_id]) AS [ColumnName],
						[ic].[index_column_id] AS [IndexColumnId]
					FROM
						[sys].[index_columns] [ic]
					WHERE
						[ic].[object_id] = [i].[object_id]
					AND
						[ic].[index_id] = [i].[index_id]
					AND
						[ic].[key_ordinal] = 0
					AND
						[ic].[is_included_column] = 1
					ORDER BY
						[ic].[index_column_id]
					FOR JSON PATH, INCLUDE_NULL_VALUES
				) AS [IncludedColumns],
				[ep].[value] AS [IndexDescription],
				[i].[is_unique] AS [IsUnique],
				[i].[is_unique_constraint] AS [IsUniqueConstraint],
				[i].[is_primary_key] AS [IsPrimaryKey],
				[i].[is_disabled] AS [IsDisabled],
				[i].[has_filter] AS [HasFilter],
				[i].[filter_definition] AS [FilterDefinition]
			FROM
				[sys].[indexes] [i]
			LEFT JOIN
				[sys].[extended_properties] [ep] ON [ep].[class] = 7 AND [ep].[name] = N'MS_Description' AND [i].[object_id] = [ep].[major_id] AND [i].[index_id] = [ep].[minor_id]
			WHERE
				[i].[object_id] = [t].[object_id]
			AND
				[i].[type_desc] = N'CLUSTERED'
			FOR JSON PATH, INCLUDE_NULL_VALUES
		) AS [ClusteredIndexes],
		(
			SELECT
				[i].[name] AS [IndexName],
				[i].[index_id] AS [IndexId],
				(
					SELECT
						COL_NAME([ic].[object_id], [ic].[column_id]) AS [ColumnName],
						[ic].[key_ordinal] AS [IndexOrdinal]
					FROM
						[sys].[index_columns] [ic]
					WHERE
						[ic].[object_id] = [i].[object_id]
					AND
						[ic].[index_id] = [i].[index_id]
					AND
						[ic].[key_ordinal] > 0
					ORDER BY
						[ic].[key_ordinal] ASC
					FOR JSON PATH, INCLUDE_NULL_VALUES
				) AS [IndexColumns],
				(
					SELECT
						COL_NAME([ic].[object_id], [ic].[column_id]) AS [ColumnName],
						[ic].[index_column_id] AS [IndexColumnId]
					FROM
						[sys].[index_columns] [ic]
					WHERE
						[ic].[object_id] = [i].[object_id]
					AND
						[ic].[index_id] = [i].[index_id]
					AND
						[ic].[key_ordinal] = 0
					AND
						[ic].[is_included_column] = 1
					ORDER BY
						[ic].[index_column_id]
					FOR JSON PATH, INCLUDE_NULL_VALUES
				) AS [IncludedColumns],
				[ep].[value] AS [IndexDescription],
				[i].[is_unique] AS [IsUnique],
				[i].[is_unique_constraint] AS [IsUniqueConstraint],
				[i].[is_primary_key] AS [IsPrimaryKey],
				[i].[is_disabled] AS [IsDisabled],
				[i].[has_filter] AS [HasFilter],
				[i].[filter_definition] AS [FilterDefinition]
			FROM
				[sys].[indexes] [i]
			LEFT JOIN
				[sys].[extended_properties] [ep] ON [ep].[class] = 7 AND [ep].[name] = N'MS_Description' AND [i].[object_id] = [ep].[major_id] AND [i].[index_id] = [ep].[minor_id]
			WHERE
				[i].[object_id] = [t].[object_id]
			AND
				[i].[type_desc] = N'NONCLUSTERED'
			ORDER BY
				[i].[index_id] ASC
			FOR JSON PATH, INCLUDE_NULL_VALUES
		) AS [NonclusteredIndexes]
	FROM
		[sys].[tables] [t]
),

/* Table permissions */
[cteTablePermissions] AS (
	SELECT
		[dp].[major_id] AS [ObjectId],
		STRING_AGG(
			[dp].[state_desc] + N' ' + [dp].[permission_name] + N' TO ' + 
			COALESCE([grantee].[name], 'Unknown') COLLATE SQL_Latin1_General_CP1_CI_AS + N' BY ' + 
			COALESCE([grantor].[name], 'Unknown') COLLATE SQL_Latin1_General_CP1_CI_AS, N', '
		) WITHIN GROUP (ORDER BY COALESCE([grantee].[name], 'Unknown') ASC, [dp].[state] ASC, [dp].[permission_name] ASC) AS [TablePermissions]
	FROM
		[sys].[database_permissions] [dp]
	LEFT JOIN
		[sys].[database_principals] [grantor] ON [dp].[grantor_principal_id] = [grantor].[principal_id]
	LEFT JOIN 
		[sys].[database_principals] [grantee] ON [dp].[grantee_principal_id] = [grantee].[principal_id]
	INNER JOIN
		[sys].[tables] [st] ON [dp].[major_id] = [st].[object_id]
	WHERE
		[dp].[class] = 1
	AND
		[dp].[minor_id] = 0
	GROUP BY
		[dp].[major_id]
)

SELECT
	[t].[name] AS [TableName], 
	[t].[object_id] AS [ObjectId],
	SCHEMA_NAME([t].[schema_id]) AS [SchemaName], 
	[t].[type_desc] AS [Type], 
	[t].[create_date] AS [CreatedOn], 
	[t].[modify_date] AS [LastModifiedOn], 
	[ep].[value] AS [Description],
	[cteTC].[Columns],
	[cteCS].[TotalColumnCount],
	CASE
		WHEN [cteCS].[ComputedColumnsCount] > 0 
			THEN CAST(1 AS bit)
		ELSE
			CAST(0 AS bit)
	END AS [HasComputedColumns],
	[cteCS].[ComputedColumnsCount],
	CASE
		WHEN [cteCS].[HiddenColumnsCount] > 0 
			THEN CAST(1 AS bit)
		ELSE
			CAST(0 AS bit)
	END AS [HasHiddenColumns],
	[cteCS].[HiddenColumnsCount],
	CASE
		WHEN [cteCS].[MaskedColumnsCount] > 0 
			THEN CAST(1 AS bit)
		ELSE
			CAST(0 AS bit)
	END AS [HasMaskedColumns],
	[cteCS].[MaskedColumnsCount],
	[cteRC].[RowCount],
	CASE
		WHEN [t].[principal_id] IS NULL
			THEN N'dbo'
		ELSE
			[dp].[name]
	END AS [OwningPrincipal],
	CASE
		WHEN [ctePK].[PrimaryKey] IS NOT NULL
			THEN CAST(1 AS bit)
		ELSE
			CAST(0 AS bit)
	END AS [HasPrimaryKey],
	[ctePK].[PrimaryKey],
	CASE
		WHEN [cteUC].[UniqueConstraint] IS NOT NULL
			THEN CAST(1 AS bit)
		ELSE
			CAST(0 AS bit)
	END AS [HasUniqueConstraint],
	[cteUC].[UniqueConstraint],
	CASE
		WHEN [cteI].[ClusteredIndexes] IS NOT NULL
			THEN CAST(1 AS bit)
		ELSE
			CAST(0 AS bit)
	END AS [HasClusteredIndex],
	[cteI].[ClusteredIndexes],
	CASE
		WHEN [cteI].[NonclusteredIndexes] IS NOT NULL
			THEN CAST(1 AS bit)
		ELSE
			CAST(0 AS bit)
	END AS [HasNonclusteredIndex],
	[cteI].[NonclusteredIndexes],
	[t].[is_ms_shipped] AS [IsMsShipped],
	[cteTP].[TablePermissions]
FROM
	[sys].[tables] [t]
LEFT JOIN
	[sys].[database_principals] [dp] ON [t].[principal_id] = [dp].[principal_id]
LEFT JOIN
	[sys].[extended_properties] [ep] ON [ep].[class] = 1 AND [ep].[minor_id] = 0 AND [ep].[name] = N'MS_Description' AND [t].[object_id] = [ep].[major_id]
LEFT JOIN
	[cteColumnStats] [cteCS] ON [t].[object_id] = [cteCS].[ObjectId]
LEFT JOIN
	[cteTableColumns] [cteTC] ON [t].[object_id] = [cteTC].[ObjectId]
LEFT JOIN
	[cteRowCount] [cteRC] ON [t].[object_id] = [cteRC].[ObjectId]
LEFT JOIN
	[ctePrimaryKey] [ctePK] ON [t].[object_id] = [ctePK].[ObjectId]
LEFT JOIN
	[cteUniqueContraint] [cteUC] ON [t].[object_id] = [cteUC].[ObjectId]
LEFT JOIN
	[cteIndexes] [cteI] ON [t].[object_id] = [cteI].[ObjectId]
LEFT JOIN
	[cteTablePermissions] [cteTP] ON [t].[object_id] = [cteTP].[ObjectId];