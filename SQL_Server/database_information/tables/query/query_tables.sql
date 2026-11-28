--USE [DatabaseName];
--GO

/* ========== Columns ========== */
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

/* ========== Row count ========== */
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

/* ========== Primary key ========== */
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

/* ========== Unique contraint ========== */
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

/* ========== Indexes ========== */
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
			ORDER BY
				[i].[index_id] ASC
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
		) AS [NonclusteredIndexes],
		(
			SELECT
				[xi].[name] AS [IndexName],
				[xi].[index_id] AS [IndexId],
				(
					SELECT
						COL_NAME([ic].[object_id], [ic].[column_id]) AS [ColumnName],
						[ic].[column_id] AS [ColumnId]
					FROM
						[sys].[index_columns] [ic]
					WHERE
						[ic].[object_id] = [xi].[object_id]
					AND
						[ic].[index_id] = [xi].[index_id]
					AND
						[ic].[key_ordinal] = 0
					ORDER BY
						[ic].[column_id] ASC
					FOR JSON PATH, INCLUDE_NULL_VALUES
				) AS [IndexColumns],
				[xi].[xml_index_type_description] AS [XMLIndexTypeDescription],
				[xi].[secondary_type_desc] AS [SecondaryTypeDesc],
				[xi].[using_xml_index_id] AS [UsingXMLIndexId],
				[ep].[value] AS [IndexDescription],
				[xi].[is_unique] AS [IsUnique],
				[xi].[is_unique_constraint] AS [IsUniqueConstraint],
				[xi].[is_primary_key] AS [IsPrimaryKey],
				[xi].[is_disabled] AS [IsDisabled],
				[xi].[has_filter] AS [HasFilter],
				[xi].[filter_definition] AS [FilterDefinition]
			FROM
				[sys].[xml_indexes] [xi]
			LEFT JOIN
				[sys].[extended_properties] [ep] ON [ep].[class] = 7 AND [ep].[name] = N'MS_Description' AND [xi].[object_id] = [ep].[major_id] AND [xi].[index_id] = [ep].[minor_id]
			WHERE
				[xi].[object_id] = [t].[object_id]
			AND
				[xi].[type_desc] = N'XML'
			ORDER BY
				[xi].[index_id] ASC
			FOR JSON PATH, INCLUDE_NULL_VALUES
		) AS [XMLIndexes],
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
				[i].[type_desc] = N'SPATIAL'
			ORDER BY
				[i].[index_id] ASC
			FOR JSON PATH, INCLUDE_NULL_VALUES
		) AS [SpatialIndexes],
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
				[i].[type_desc] = N'CLUSTERED COLUMNSTORE'
			ORDER BY
				[i].[index_id] ASC
			FOR JSON PATH, INCLUDE_NULL_VALUES
		) AS [ClusteredColumnstoreIndexes],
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
				[i].[type_desc] = N'NONCLUSTERED COLUMNSTORE'
			ORDER BY
				[i].[index_id] ASC
			FOR JSON PATH, INCLUDE_NULL_VALUES
		) AS [NonclusteredColumnstoreIndexes]
	FROM
		[sys].[tables] [t]
),

/* ========== Triggers ========== */
[cteTriggers] AS (
	SELECT
		[t].[object_id] AS [ObjectId],
		(
			SELECT
				[trg].[name] AS [TriggerName],
				[trg].[object_id] AS [ObjectId],
				[ep].[value] AS [Description],
				[trg].[type_desc] AS [Type],
				[trg].[is_disabled] AS [IsDisabled]
			FROM
				[sys].[triggers] [trg]
			LEFT JOIN
				[sys].[extended_properties] [ep] ON [ep].[class] = 1 AND [ep].[name] = N'MS_Description' AND [trg].[object_id] = [ep].[major_id] AND [ep].[minor_id] = 0
			WHERE
				[trg].[parent_id] = [t].[object_id]
			AND
				[trg].[parent_class] = 1
			ORDER BY
				[trg].[object_id] ASC
			FOR JSON PATH, INCLUDE_NULL_VALUES
		) AS [Triggers]
	FROM
		[sys].[tables] [t]
),

[cteTriggerStats] AS (
	SELECT
		[trg].[parent_id] AS [ObjectId],
		COUNT(*) AS [TotalTriggersCount],
		SUM(CASE WHEN [trg].[is_disabled] = 0 THEN 1 ELSE 0 END) AS [ActiveTriggersCount],
		SUM(CASE WHEN [trg].[is_disabled] = 1 THEN 1 ELSE 0 END) AS [DisabledTriggersCount]
	FROM
		[sys].[triggers] [trg]
	WHERE
		[trg].[parent_class] = 1
	GROUP BY
		[trg].[parent_id]
),

/* ========== Statistics ========== */
[cteStatistics] AS (
	SELECT
		[t].[object_id] AS [ObjectId],
		(
			SELECT
				[st].[name] AS [StatisticName],
				[st].[stats_id] AS [StatsId],
				(
					SELECT
						[stc].[stats_column_id] AS [StatsColumnId],
						COL_NAME([stc].[object_id], [stc].[column_id]) AS [ColumnName]
					FROM
						[sys].[stats_columns] [stc]
					WHERE
						[stc].[object_id] = [st].[object_id]
					AND
						[stc].[stats_id] = [st].[stats_id]
					ORDER BY 
						[stc].[stats_column_id] ASC
					FOR JSON PATH, INCLUDE_NULL_VALUES
				) AS [Columns],
				[st].[auto_created] AS [AutoCreated],
				[st].[user_created] AS [UserCreated],
				[st].[no_recompute] AS [NoRecompute],
				[st].[has_filter] AS [HasFilter],
				[st].[filter_definition] AS [FilterDefinition],
				[st].[is_temporary] AS [IsTemporary],
				[st].[is_incremental] AS [IsIncremental]
			FROM
				[sys].[stats] [st]
			WHERE
				[st].[object_id] = [t].[object_id] 
			ORDER BY
				[st].[stats_id] ASC
			FOR JSON PATH, INCLUDE_NULL_VALUES
		) AS [Statistics]
	FROM
		[sys].[tables] [t]
),

[cteStatisticsCounts] AS (
	SELECT
		[st].[object_id] AS [ObjectId],
		COUNT(*) AS [TotalStatisticsCount]
	FROM
		[sys].[stats] [st]
	GROUP BY
		[st].[object_id]
),

/* ========== Dependencies ========== */
[cteReferencedObjects] AS (
	SELECT
		[t].[object_id] AS [ObjectId],
		(
			SELECT
				[sed].[referenced_database_name] AS [ReferencedDatabaseName],
				[sed].[referenced_schema_name] AS [ReferencedSchemaName],
				[sed].[referenced_entity_name] AS [ReferencedObjectName],
				[sed].[referenced_id] AS [ReferencedObjectId]
			FROM
				[sys].[sql_expression_dependencies] [sed]
			WHERE
				[sed].[referencing_id] = [t].[object_id]
			AND
				[sed].[referenced_class] = 1
			AND
				[sed].[referenced_minor_id] = 0
			ORDER BY
				[ReferencedDatabaseName] ASC,
				[ReferencedSchemaName] ASC,
				[ReferencedObjectName] ASC
			FOR JSON PATH, INCLUDE_NULL_VALUES
		) AS [ReferencedObjects]
	FROM
		[sys].[tables] [t]
),

[cteReferencingObjects] AS (
	SELECT
		[t].[object_id] AS [ObjectId],
		(
			SELECT
				OBJECT_SCHEMA_NAME([sed].[referencing_id]) AS [ReferencingSchemaName],
				OBJECT_NAME([sed].[referencing_id]) AS [ReferencingObjectName],
				[sed].[referencing_id] AS [ReferencingObjectId]
			FROM
				[sys].[sql_expression_dependencies] [sed]
			WHERE
				[sed].[referenced_id] = [t].[object_id]
			AND
				[sed].[referencing_class] = 1
			AND
				[sed].[referencing_minor_id] = 0
			ORDER BY
				[ReferencingSchemaName] ASC,
				[ReferencingObjectName] ASC
			FOR JSON PATH, INCLUDE_NULL_VALUES
		) AS [ReferencingObjects]
	FROM
		[sys].[tables] [t]
),

/* ========== Permissions ========== */
[ctePermissions] AS (
	SELECT
		[t].[object_id] AS [ObjectId],
		(
			SELECT
				[grantor].[name] AS [GrantorName],
				[dp].[state_desc] AS [StateDesc],
				[dp].[permission_name] AS [PermissionName],
				[grantee].[name] AS [GranteeName]
			FROM
				[sys].[database_permissions] [dp]
			LEFT JOIN
				[sys].[database_principals] [grantor] ON [dp].[grantor_principal_id] = [grantor].[principal_id]
			LEFT JOIN 
				[sys].[database_principals] [grantee] ON [dp].[grantee_principal_id] = [grantee].[principal_id]
			WHERE
				[dp].[major_id] = [t].[object_id]
			AND
				[dp].[class] = 1
			AND
				[dp].[minor_id] = 0
			ORDER BY 
				[GranteeName] ASC, 
				[dp].[state] ASC, 
				PermissionName ASC
			FOR JSON PATH, INCLUDE_NULL_VALUES
		) AS [Permissions]
	FROM
		[sys].[tables] [t]
),

/* ========== Pages ========== */
[cteTablePages] AS (
    SELECT 
        [t].[object_id] AS [ObjectId],
        SUM([au].[total_pages]) AS [TotalPages],
        SUM([au].[data_pages]) AS [DataPages],
		SUM([au].[used_pages]) - SUM(CASE WHEN [i].[index_id] IN (0, 1) THEN [au].[data_pages] ELSE 0 END) AS [IndexPages],
		SUM([au].[used_pages]) AS [UsedPages],
        SUM([au].[total_pages]) - SUM([au].[used_pages]) AS [UnusedPages]
    FROM 
        [sys].[tables] [t]
    INNER JOIN      
        [sys].[indexes] [i] ON [t].[object_id] = [i].[object_id]
    INNER JOIN 
        [sys].[partitions] [p] ON [i].[object_id] = [p].[object_id] AND [i].[index_id] = [p].[index_id]
    INNER JOIN 
        [sys].[allocation_units] [au] ON [au].[container_id] = CASE WHEN [au].[type] IN (1, 3) THEN [p].[hobt_id] ELSE [p].[partition_id] END 
    GROUP BY 
        [t].[object_id]
)

SELECT
	[t].[name] AS [TableName], 
	[t].[object_id] AS [ObjectId],
	SCHEMA_NAME([t].[schema_id]) AS [SchemaName], 
	[t].[type_desc] AS [Type],
	[t].[is_ms_shipped] AS [IsMsShipped],
	[t].[create_date] AS [CreatedOn], 
	[t].[modify_date] AS [LastModifiedOn], 
	[ep].[value] AS [Description],
	/* ========== Columns ========== */
	[cteTC].[Columns],
	COALESCE([cteCS].[TotalColumnCount], 0) AS [TotalColumnCount],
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
	/* ========== Keys ========== */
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
	/* ========== Indexes ========== */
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
	CASE
		WHEN [cteI].[XMLIndexes] IS NOT NULL
			THEN CAST(1 AS bit)
		ELSE
			CAST(0 AS bit)
	END AS [HasXMLIndex],
	[cteI].[XMLIndexes],
	CASE
		WHEN [cteI].[SpatialIndexes] IS NOT NULL
			THEN CAST(1 AS bit)
		ELSE
			CAST(0 AS bit)
	END AS [HasSpatialIndex],
	[cteI].[SpatialIndexes],
	CASE
		WHEN [cteI].[ClusteredColumnstoreIndexes] IS NOT NULL
			THEN CAST(1 AS bit)
		ELSE
			CAST(0 AS bit)
	END AS [HasClusteredColumnstoreIndex],
	[cteI].[ClusteredColumnstoreIndexes],
	CASE
		WHEN [cteI].[NonclusteredColumnstoreIndexes] IS NOT NULL
			THEN CAST(1 AS bit)
		ELSE
			CAST(0 AS bit)
	END AS [HasNonclusteredColumnstoreIndex],
	[cteI].[NonclusteredColumnstoreIndexes],
	/* ========== Triggers ========== */
	CASE
		WHEN [cteTrg].[Triggers] IS NOT NULL
			THEN CAST(1 AS bit)
		ELSE
			CAST(0 AS bit)
	END AS [HasTriggers],
	[cteTrg].[Triggers],
	COALESCE([cteTrgs].[TotalTriggersCount], 0) AS [TotalTriggersCount],
	CASE
		WHEN [cteTrgs].[ActiveTriggersCount] > 0
			THEN CAST(1 AS bit)
		ELSE
			CAST(0 AS bit)
	END AS [HasActiveTriggers],
	COALESCE([cteTrgs].[ActiveTriggersCount], 0) AS [ActiveTriggersCount],
	CASE
		WHEN [cteTrgs].[DisabledTriggersCount] > 0
			THEN CAST(1 AS bit)
		ELSE
			CAST(0 AS bit)
	END AS [HasDisabledTriggers],
	COALESCE([cteTrgs].[DisabledTriggersCount], 0) AS [DisabledTriggersCount],
	/* ========== Statistics ========== */
	[cteS].[Statistics],
	[cteSC].[TotalStatisticsCount],
	/* ========== Dependencies ========== */
	[cteRfO].[ReferencingObjects],
	[cteRfdO].[ReferencedObjects],
	/* ========== Permissions ========== */
	[cteP].[Permissions],
	/* ========== Pages ========== */
	[cteTPag].[TotalPages],
	[cteTPag].[UsedPages],
	[cteTPag].[UnusedPages],
	[cteTPag].[IndexPages],
	[cteTPag].[DataPages],
	/* ========== Memory ========== */
	ISNULL([cteTPag].[TotalPages], 0) * 8 AS [ReservedSpaceKB],
    (1.0 * ISNULL([cteTPag].[TotalPages], 0) * 8) / 1024 AS [ReservedSpaceMB],
    (1.0 * ISNULL([cteTPag].[TotalPages], 0) * 8) / 1024 / 1024 AS [ReservedSpaceGB],
    ISNULL([cteTPag].[UsedPages], 0) * 8 AS [UsedSpaceKB],
    (1.0 * ISNULL([cteTPag].[UsedPages], 0) * 8) / 1024 AS [UsedSpaceMB],
    (1.0 * ISNULL([cteTPag].[UsedPages], 0) * 8) / 1024 / 1024 AS [UsedSpaceGB],
    ISNULL([cteTPag].[UnusedPages], 0) * 8 AS [UnusedSpaceKB],
    (1.0 * ISNULL([cteTPag].[UnusedPages], 0) * 8) / 1024 AS [UnusedSpaceMB],
    (1.0 * ISNULL([cteTPag].[UnusedPages], 0) * 8) / 1024 / 1024 AS [UnusedSpaceGB],
    ISNULL([cteTPag].[IndexPages], 0) * 8 AS [IndexSizeKB],
    (1.0 * ISNULL([cteTPag].[IndexPages], 0) * 8) / 1024 AS [IndexSizeMB],
    (1.0 * ISNULL([cteTPag].[IndexPages], 0) * 8) / 1024 / 1024 AS [IndexSizeGB],
    ISNULL([cteTPag].[DataPages], 0) * 8 AS [DataSizeKB],
    (1.0 * ISNULL([cteTPag].[DataPages], 0) * 8) / 1024 AS [DataSizeMB],
    (1.0 * ISNULL([cteTPag].[DataPages], 0) * 8) / 1024 / 1024 AS [DataSizeGB]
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
	[cteTriggers] [cteTrg] ON [t].[object_id] = [cteTrg].[ObjectId]
LEFT JOIN
	[cteTriggerStats] [cteTrgs] ON [t].[object_id] = [cteTrgs].[ObjectId]
LEFT JOIN
	[cteStatistics] [cteS] ON [t].[object_id] = [cteS].[ObjectId]
LEFT JOIN
	[cteStatisticsCounts] [cteSC] ON [t].[object_id] = [cteSC].[ObjectId]
LEFT JOIN
	[cteReferencingObjects] [cteRfO] ON [t].[object_id] = [cteRfO].[ObjectId]
LEFT JOIN
	[cteReferencedObjects] [cteRfdO] ON [t].[object_id] = [cteRfdO].[ObjectId]
LEFT JOIN
	[ctePermissions] [cteP] ON [t].[object_id] = [cteP].[ObjectId]
LEFT JOIN
	[cteTablePages] [cteTPag] ON [t].[object_id] = [cteTPag].[ObjectId];