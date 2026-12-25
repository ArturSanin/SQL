USE [DatabaseName];
GO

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

[cteColumns] AS (
	SELECT
		[t].[object_id] AS [ObjectId],
		(
			SELECT
				[c].[name] AS [ColumnName],
				[c].[column_id] AS [ColumnId],
				[ep].[value] AS [ColumnDescription],
				[cteCDT].[DataType],
				COLUMNPROPERTY([c].[object_id], [c].[name], N'ordinal') AS [OrdinalPosition],
				[c].[collation_name] AS [CollationName],
				[c].[is_nullable] AS [IsNullable],
				[c].[is_rowguidcol] AS [IsRowguidcol],
				[c].[is_identity] AS [IsIdentity],
				[c].[is_computed] AS [IsComputed],
				[c].[is_filestream] AS [IsFilestream],
				[c].[is_replicated] AS [IsReplicated],
				[c].[is_non_sql_subscribed] AS [IsNonSqlSubscribed],
				[c].[is_merge_published] AS [IsMergePublished],
				[c].[is_dts_replicated] AS [IsDTSReplicated],
				[c].[is_xml_document] AS [IsXMLDocument],
				[c].[xml_collection_id] AS [XMLCollectionId],
				[c].[default_object_id] AS [DefaultObjectId],
				[c].[rule_object_id] AS [RuleObjectId],
				[c].[generated_always_type_desc] AS [GeneratedAlwaysType],
				[c].[encryption_type_desc] AS [EncryptionType],
				[c].[encryption_algorithm_name] AS [EncryptionAlgorithmName],
				[c].[column_encryption_key_id] AS [ColumnEncryptionKeyId],
				[c].[column_encryption_key_database_name] AS [ColumnEncryptionKeyDatabaseName],
				[c].[is_sparse] AS [IsSparse],
				[c].[is_column_set] AS [IsColumnSet],
				[c].[is_hidden] AS [IsHidden],
				[c].[is_masked] AS [IsMasked],
				[c].[graph_type_desc] AS [GraphType],
				[c].[is_data_deletion_filter_column] AS [IsDataDeletionFilterColumn],
				[c].[ledger_view_column_type_desc] AS [LedgerViewColumnType],
				[c].[is_dropped_ledger_column] AS [IsDroppedLedgerColumn]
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
		SUM(CASE WHEN [c].[is_computed] = 1 THEN 1 ELSE 0 END) AS [ComputedColumnCount],
		SUM(CASE WHEN [c].[is_hidden] = 1 THEN 1 ELSE 0 END) AS [HiddenColumnCount],
		SUM(CASE WHEN [c].[is_masked] = 1 THEN 1 ELSE 0 END) AS [MaskedColumnCount]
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

/* ========== Keys ========== */
[ctePrimaryKey] AS (
	SELECT
		[t].[object_id] AS [ObjectId],
		(
			SELECT
				[kc].[name] AS [PrimaryKeyConstraintName],
				[kc].[object_id] AS [PrimaryKeyConstraintObjectId],
				[ep].[value] AS [PrimaryKeyConstraintDescription],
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
				(
					SELECT
						COUNT(*)
					FROM
						[sys].[index_columns] [ic]
					WHERE
						[ic].[object_id] = [kc].[parent_object_id]
					AND
						[ic].[index_id] = [kc].[unique_index_id]
					AND
						[ic].[key_ordinal] > 0
				) AS [PrimaryKeyColumnCount],
				[kc].[is_published] AS [PrimaryKeyConstraintIsPublished],
				[kc].[is_schema_published] AS [PrimaryKeyConstraintIsSchemaPublished],
				[kc].[unique_index_id] AS [PrimaryKeyConstraintUniqueIndexId],
				[kc].[is_system_named] AS [PrimaryKeyConstraintIsSystemNamed],
				[kc].[is_enforced] AS [PrimaryKeyConstraintIsEnforced]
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

[cteUniqueConstraint] AS (
	SELECT
		[t].[object_id] AS [ObjectId],
		(
			SELECT
				[kc].[name] AS [UniqueConstraintName],
				[kc].[object_id] AS [UniqueConstraintObjectId],
				[ep].[value] AS [UniqueConstraintDescription],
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
				(
					SELECT
						COUNT(*)
					FROM
						[sys].[index_columns] [ic]
					WHERE
						[ic].[object_id] = [kc].[parent_object_id]
					AND
						[ic].[index_id] = [kc].[unique_index_id]
					AND
						[ic].[key_ordinal] > 0
				) AS [UniqueConstraintColumnCount],
				[kc].[is_published] AS [UniqueConstraintIsPublished],
				[kc].[is_schema_published] AS [UniqueConstraintIsSchemaPublished],
				[kc].[unique_index_id] AS [UniqueConstraintUniqueIndexId],
				[kc].[is_system_named] AS [UniqueConstraintIsSystemNamed],
				[kc].[is_enforced] AS [UniqueConstraintIsEnforced]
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

[cteForeignKeys] AS (
	SELECT
		[t].[object_id] AS [ObjectId],
		(
			SELECT
				[fk].[name] AS [ForeignKeyConstraintName],
				[fk].[object_id] AS [ForeignKeyConstraintObjectId],
				[ep].[value] [ForeignKeyConstraintDescription],
				(
					SELECT
						COL_NAME([fkc].[parent_object_id], [fkc].[parent_column_id]) AS [ConstraintColumnName],
						[fkc].[constraint_column_id] AS [ConstraintColumnId]
					FROM
						[sys].[foreign_key_columns] [fkc]
					WHERE
						[fkc].[constraint_object_id] = [fk].[object_id]
					AND
						[fkc].[parent_object_id] = [fk].[parent_object_id]
					ORDER BY
						[fkc].[constraint_column_id] ASC
					FOR JSON PATH, INCLUDE_NULL_VALUES
				) AS [ForeignKeyColumns],
				(
					SELECT
						COUNT(*)
					FROM
						[sys].[foreign_key_columns] [fkc]
					WHERE
						[fkc].[constraint_object_id] = [fk].[object_id]
					AND
						[fkc].[parent_object_id] = [fk].[parent_object_id]
				) AS [ForeignKeyColumnCount],
				QUOTENAME(OBJECT_SCHEMA_NAME([fk].[referenced_object_id])) + N'.' + QUOTENAME(OBJECT_NAME([fk].[referenced_object_id])) AS [ForeignKeyReferencedObject],
				(
					SELECT
						COL_NAME([fkc].[referenced_object_id], [fkc].[referenced_column_id]) AS [ReferencedColumnName],
						OBJECT_SCHEMA_NAME([fkc].[referenced_object_id]) AS [ReferencedObjectSchema],
						OBJECT_NAME([fkc].[referenced_object_id]) AS [ReferencedObjectName],
						QUOTENAME(OBJECT_SCHEMA_NAME([fk].[parent_object_id])) + N'.' + QUOTENAME(OBJECT_NAME([fk].[parent_object_id])) + N'.' + QUOTENAME(COL_NAME([fkc].[parent_object_id], [fkc].[parent_column_id])) AS [ReferencingColumnName]
					FROM
						[sys].[foreign_key_columns] [fkc]
					WHERE
						[fkc].[constraint_object_id] = [fk].[object_id]
					AND
						[fkc].[referenced_object_id] = [fk].[referenced_object_id]
					ORDER BY
						[fkc].[constraint_column_id] ASC
					FOR JSON PATH, INCLUDE_NULL_VALUES
				) AS [ForeignKeyReferencedColumns],
				[fk].[is_published] AS [ForeignKeyConstraintIsPublished],
				[fk].[is_schema_published] AS [ForeignKeyConstraintIsSchemaPublished],
				[fk].[key_index_id] AS [ForeignKeyConstraintKeyIndexId],
				[fk].[is_disabled] AS [ForeignKeyConstraintIsDisabled],
				[fk].[is_not_for_replication] AS [ForeignKeyConstraintIsNotForReplication],
				[fk].[is_not_trusted] AS [ForeignKeyConstraintIsNotTrusted],
				[fk].[delete_referential_action_desc] AS [ForeignKeyConstraintDeleteReferentialAction],
				[fk].[update_referential_action_desc] AS [ForeignKeyConstraintUpdateReferentialAction],
				[fk].[is_system_named] AS [ForeignKeyConstraintIsSystemNamed]
			FROM
				[sys].[foreign_keys] [fk]
			LEFT JOIN
				[sys].[extended_properties] [ep] ON [ep].[class] = 1 AND [ep].[name] = N'MS_Description' AND [fk].[object_id] = [ep].[major_id] AND [ep].[minor_id] = 0
			WHERE
				[fk].[parent_object_id] = [t].[object_id]
			ORDER BY
				[fk].[object_id] ASC
			FOR JSON PATH, INCLUDE_NULL_VALUES
		) AS [ForeignKeys]
	FROM
		[sys].[tables] [t]
),

/* ========== Constraints ========== */
[cteCheckConstraints] AS (
	SELECT
		[t].[object_id] AS [ObjectId],
		(
			SELECT
				[cc].[name] AS [CheckConstraintName],
				[cc].[object_id] AS [CheckConstraintObjectId],
				[ep].[value] [CheckConstraintDescription],
				COL_NAME([cc].[parent_object_id], [cc].[parent_column_id]) AS [CheckConstraintOnColumn],
				[cc].[definition] AS [CheckConstraintDefinition],
				[cc].[is_published] AS [CheckConstraintIsPublished],
				[cc].[is_schema_published] AS [CheckConstraintIsSchemaPublished],
				[cc].[is_disabled] AS [CheckConstraintIsDisabled],
				[cc].[is_not_for_replication] AS [CheckConstraintIsNotForReplication],
				[cc].[is_not_trusted] AS [CheckConstraintIsNotTrusted],
				[cc].[uses_database_collation] AS [CheckConstraintUsesDatabaseCollation],
				[cc].[is_system_named] AS [CheckConstraintIsSystemNamed]
			FROM
				[sys].[check_constraints] [cc]
			LEFT JOIN
				[sys].[extended_properties] [ep] ON [ep].[class] = 1 AND [ep].[name] = N'MS_Description' AND [cc].[object_id] = [ep].[major_id] AND [ep].[minor_id] = 0
			WHERE
				[cc].[parent_object_id] = [t].[object_id]
			ORDER BY
				[cc].[object_id] ASC
			FOR JSON PATH, INCLUDE_NULL_VALUES
		) AS [CheckConstraints]
	FROM
		[sys].[tables] [t]
),

[cteDefaultConstraints] AS (
	SELECT
		[t].[object_id] AS [ObjectId],
		(
			SELECT
				[dc].[name] AS [DefaultConstraintName],
				[dc].[object_id] AS [DefaultConstraintObjectId],
				[ep].[value] AS [DefaultConstraintDescription],
				COL_NAME([dc].[parent_object_id], [dc].[parent_column_id]) AS [DefaultConstraintOnColumn],
				[dc].[definition] AS [DefaultConstraintDefinition],
				[dc].[is_published] AS [DefaultConstraintIsPublished],
				[dc].[is_schema_published] AS [DefaultConstraintIsSchemaPublished],
				[dc].[is_system_named] AS [DefaultConstraintIsSystemNamed]
			FROM
				[sys].[default_constraints] [dc]
			LEFT JOIN
				[sys].[extended_properties] [ep] ON [ep].[class] = 1 AND [ep].[name] = N'MS_Description' AND [dc].[object_id] = [ep].[major_id] AND [ep].[minor_id] = 0
			WHERE
				[dc].[parent_object_id] = [t].[object_id]
			ORDER BY
				[dc].[object_id] ASC
			FOR JSON PATH, INCLUDE_NULL_VALUES
		) AS [DefaultConstraints]
	FROM
		[sys].[tables] [t]
),

/* ========== Indexes ========== */
[cteIndexes] AS (
	SELECT
		[t].[object_id] AS [ObjectId],
		(
			SELECT
				[i].[name] AS [ClusteredIndexName],
				[i].[index_id] AS [ClusteredIndexIndexId],
				[ep].[value] AS [ClusteredIndexDescription],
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
				) AS [ClusteredIndexColumns],
				[i].[is_unique] AS [ClusteredIndexIsUnique],
				[i].[is_unique_constraint] AS [ClusteredIndexIsUniqueConstraint],
				[i].[is_primary_key] AS [ClusteredIndexIsPrimaryKey],
				[i].[is_disabled] AS [ClusteredIndexIsDisabled],
				[i].[has_filter] AS [ClusteredIndexHasFilter],
				[i].[filter_definition] AS [ClusteredIndexFilterDefinition],
				[i].[data_space_id] AS [ClusteredIndexDataSpaceId],
				[i].[ignore_dup_key] AS [ClusteredIndexIgnoreDupKey],
				[i].[fill_factor] AS [ClusteredIndexFillFactor],
				[i].[is_padded] AS [ClusteredIndexIsPadded],
				[i].[is_hypothetical] AS [ClusteredIndexIsHypothetical],
				[i].[is_ignored_in_optimization] AS [ClusteredIndexIsIgnoredInOptimization],
				[i].[allow_row_locks] AS [ClusteredIndexAllowRowLocks],
				[i].[allow_page_locks] AS [ClusteredIndexAllowPageLocks],
				[i].[compression_delay] AS [ClusteredIndexCompressionDelay],
				[i].[suppress_dup_key_messages] AS [ClusteredIndexSuppressDupKeyMessages],
				[i].[auto_created] AS [ClusteredIndexAutoCreated],
				[i].[optimize_for_sequential_key] AS [ClusteredIndexOptimizeForSequentialKey]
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
				[i].[name] AS [NonclusteredIndexName],
				[i].[index_id] AS [NonclusteredIndexIndexId],
				[ep].[value] AS [NonclusteredIndexDescription],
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
				) AS [NonclusteredIndexColumns],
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
				) AS [NonclusteredIndexIncludedColumns],
				[i].[is_unique] AS [NonclusteredIndexIsUnique],
				[i].[is_unique_constraint] AS [NonclusteredIndexIsUniqueConstraint],
				[i].[is_primary_key] AS [NonclusteredIndexIsPrimaryKey],
				[i].[is_disabled] AS [NonclusteredIndexIsDisabled],
				[i].[has_filter] AS [NonclusteredIndexHasFilter],
				[i].[filter_definition] AS [NonclusteredIndexFilterDefinition],
				[i].[data_space_id] AS [NonclusteredIndexDataSpaceId],
				[i].[ignore_dup_key] AS [NonclusteredIndexIgnoreDupKey],
				[i].[fill_factor] AS [NonclusteredIndexFillFactor],
				[i].[is_padded] AS [NonclusteredIndexIsPadded],
				[i].[is_hypothetical] AS [NonclusteredIndexIsHypothetical],
				[i].[is_ignored_in_optimization] AS [NonclusteredIndexIsIgnoredInOptimization],
				[i].[allow_row_locks] AS [NonclusteredIndexAllowRowLocks],
				[i].[allow_page_locks] AS [NonclusteredIndexAllowPageLocks],
				[i].[compression_delay] AS [NonclusteredIndexCompressionDelay],
				[i].[suppress_dup_key_messages] AS [NonclusteredIndexSuppressDupKeyMessages],
				[i].[auto_created] AS [NonclusteredIndexAutoCreated],
				[i].[optimize_for_sequential_key] AS [NonclusteredIndexOptimizeForSequentialKey]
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
				[xi].[name] AS [XMLIndexName],
				[xi].[index_id] AS [XMLIndexIndexId],
				[ep].[value] AS [XMLIndexDescription],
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
				) AS [XMLIndexColumns],
				[xi].[xml_index_type_description] AS [XMLIndexTypeDescription],
				[xi].[secondary_type_desc] AS [XMLIndexSecondaryType],
				[xi].[using_xml_index_id] AS [XMLIndexUsingXMLIndexId],
				[xi].[path_id] AS [XMLIndexPathId],
				[xi].[is_unique] AS [XMLIndexIsUnique],
				[xi].[is_unique_constraint] AS [XMLIndexIsUniqueConstraint],
				[xi].[is_primary_key] AS [XMLIndexIsPrimaryKey],
				[xi].[is_disabled] AS [XMLIndexIsDisabled],
				[xi].[has_filter] AS [XMLIndexHasFilter],
				[xi].[filter_definition] AS [XMLIndexFilterDefinition],
				[xi].[data_space_id] AS [XMLIndexDataSpaceId],
				[xi].[ignore_dup_key] AS [XMLIndexIgnoreDupKey],
				[xi].[fill_factor] AS [XMLIndexFillFactor],
				[xi].[is_padded] AS [XMLIndexIsPadded],
				[xi].[is_hypothetical] AS [XMLIndexIsHypothetical],
				[xi].[is_ignored_in_optimization] AS [XMLIndexIsIgnoredInOptimization],
				[xi].[allow_row_locks] AS [XMLIndexAllowRowLocks],
				[xi].[allow_page_locks] AS [XMLIndexAllowPageLocks],
				[xi].[auto_created] AS [XMLIndexAutoCreated]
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
				[si].[name] AS [SpatialIndexName],
				[si].[index_id] AS [SpatialIndexIndexId],
				[ep].[value] AS [SpatialIndexDescription],
				[si].[spatial_index_type_desc] AS [SpatialIndexType],
				(
					SELECT
						COL_NAME([ic].[object_id], [ic].[column_id]) AS [ColumnName],
						[ic].[index_column_id] AS [IndexColumnId]
					FROM
						[sys].[index_columns] [ic]
					WHERE
						[ic].[object_id] = [si].[object_id]
					AND
						[ic].[index_id] = [si].[index_id]
					ORDER BY
						[ic].[index_column_id] ASC
					FOR JSON PATH, INCLUDE_NULL_VALUES
				) AS [SpatialIndexColumns],
				[si].[tessellation_scheme] AS [SpatialIndexTessellationScheme],
				(
					SELECT
						[sit].[bounding_box_xmin] AS [BoundingBoxXMin],
						[sit].[bounding_box_ymin] AS [BoundingBoxYMin],
						[sit].[bounding_box_xmax] AS [BoundingBoxXMax],
						[sit].[bounding_box_ymax] AS [BoundingBoxYMax],
						[sit].[level_1_grid_desc] AS [Level1Grid],
						[sit].[level_2_grid_desc] AS [Level2Grid],
						[sit].[level_3_grid_desc] AS [Level3Grid],
						[sit].[level_4_grid_desc] AS [Level4Grid],
						[sit].[cells_per_object] AS [CellsPerObject]
					FROM
						[sys].[spatial_index_tessellations] [sit]
					WHERE
						[sit].[object_id] = [si].[object_id]
					AND
						[sit].[index_id] = [si].[index_id]
					FOR JSON PATH, INCLUDE_NULL_VALUES
				) AS [SpatialIndexTessellation],
				[si].[is_unique] AS [SpatialIndexIsUnique],
				[si].[is_unique_constraint] AS [SpatialIndexIsUniqueConstraint],
				[si].[is_primary_key] AS [SpatialIndexIsPrimaryKey],
				[si].[is_disabled] AS [SpatialIndexIsDisabled],
				[si].[has_filter] AS [SpatialIndexHasFilter],
				[si].[filter_definition] AS [SpatialIndexFilterDefinition],
				[si].[data_space_id] AS [SpatialIndexDataSpaceId],
				[si].[ignore_dup_key] AS [SpatialIndexIgnoreDupKey],
				[si].[fill_factor] AS [SpatialIndexFillFactor],
				[si].[is_padded] AS [SpatialIndexIsPadded],
				[si].[is_hypothetical] AS [SpatialIndexIsHypothetical],
				[si].[is_ignored_in_optimization] AS [SpatialIndexIsIgnoredInOptimization],
				[si].[allow_row_locks] AS [SpatialIndexAllowRowLocks],
				[si].[allow_page_locks] AS [SpatialIndexAllowPageLocks],
				[si].[auto_created] AS [SpatialIndexAutoCreated]
			FROM
				[sys].[spatial_indexes] [si]
			LEFT JOIN
				[sys].[extended_properties] [ep] ON [ep].[class] = 7 AND [ep].[name] = N'MS_Description' AND [si].[object_id] = [ep].[major_id] AND [si].[index_id] = [ep].[minor_id]
			WHERE
				[si].[object_id] = [t].[object_id]
			AND
				[si].[type_desc] = N'SPATIAL'
			ORDER BY
				[si].[index_id] ASC
			FOR JSON PATH, INCLUDE_NULL_VALUES
		) AS [SpatialIndexes],
		(
			SELECT
				[i].[name] AS [ClusteredColumnstoreIndexName],
				[i].[index_id] AS [ClusteredColumnstoreIndexIndexId],
				[ep].[value] AS [ClusteredColumnstoreIndexDescription],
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
					ORDER BY
						[ic].[index_column_id] ASC
					FOR JSON PATH, INCLUDE_NULL_VALUES
				) AS [ClusteredColumnstoreIndexColumns],
				[i].[is_unique] AS [ClusteredColumnstoreIndexIsUnique],
				[i].[is_unique_constraint] AS [ClusteredColumnstoreIndexIsUniqueConstraint],
				[i].[is_primary_key] AS [ClusteredColumnstoreIndexIsPrimaryKey],
				[i].[is_disabled] AS [ClusteredColumnstoreIndexIsDisabled],
				[i].[has_filter] AS [ClusteredColumnstoreIndexHasFilter],
				[i].[filter_definition] AS [ClusteredColumnstoreIndexFilterDefinition],
				[i].[data_space_id] AS [ClusteredColumnstoreIndexDataSpaceId],
				[i].[ignore_dup_key] AS [ClusteredColumnstoreIndexIgnoreDupKey],
				[i].[fill_factor] AS [ClusteredColumnstoreIndexFillFactor],
				[i].[is_padded] AS [ClusteredColumnstoreIndexIsPadded],
				[i].[is_hypothetical] AS [ClusteredColumnstoreIndexIsHypothetical],
				[i].[is_ignored_in_optimization] AS [ClusteredColumnstoreIndexIsIgnoredInOptimization],
				[i].[allow_row_locks] AS [ClusteredColumnstoreIndexAllowRowLocks],
				[i].[allow_page_locks] AS [ClusteredColumnstoreIndexAllowPageLocks],
				[i].[compression_delay] AS [ClusteredColumnstoreIndexCompressionDelay],
				[i].[suppress_dup_key_messages] AS [ClusteredColumnstoreIndexSuppressDupKeyMessages],
				[i].[auto_created] AS [ClusteredColumnstoreIndexAutoCreated],
				[i].[optimize_for_sequential_key] AS [ClusteredColumnstoreIndexOptimizeForSequentialKey]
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
				[i].[name] AS [NonclusteredColumnstoreIndexName],
				[i].[index_id] AS [NonclusteredColumnstoreIndexIndexId],
				[ep].[value] AS [NonclusteredColumnstoreIndexDescription],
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
					ORDER BY
						[ic].[index_column_id] ASC
					FOR JSON PATH, INCLUDE_NULL_VALUES
				) AS [NonclusteredColumnstoreIndexColumns],
				[i].[is_disabled] AS [NonclusteredColumnstoreIndexIsDisabled],
				[i].[has_filter] AS [NonclusteredColumnstoreIndexHasFilter],
				[i].[filter_definition] AS [NonclusteredColumnstoreIndexFilterDefinition],
				[i].[data_space_id] AS [NonclusteredColumnstoreIndexDataSpaceId],
				[i].[ignore_dup_key] AS [NonclusteredColumnstoreIndexIgnoreDupKey],
				[i].[fill_factor] AS [NonclusteredColumnstoreIndexFillFactor],
				[i].[is_padded] AS [NonclusteredColumnstoreIndexIsPadded],
				[i].[is_hypothetical] AS [NonclusteredColumnstoreIndexIsHypothetical],
				[i].[is_ignored_in_optimization] AS [NonclusteredColumnstoreIndexIsIgnoredInOptimization],
				[i].[allow_row_locks] AS [NonclusteredColumnstoreIndexAllowRowLocks],
				[i].[allow_page_locks] AS [NonclusteredColumnstoreIndexAllowPageLocks],
				[i].[compression_delay] AS [NonclusteredColumnstoreIndexCompressionDelay],
				[i].[suppress_dup_key_messages] AS [NonclusteredColumnstoreIndexSuppressDupKeyMessages],
				[i].[auto_created] AS [NonclusteredColumnstoreIndexAutoCreated],
				[i].[optimize_for_sequential_key] AS [NonclusteredColumnstoreIndexOptimizeForSequentialKey]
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
		) AS [NonclusteredColumnstoreIndexes],
		(
			SELECT
				[i].[name] AS [NonclusteredHashIndexName],
				[i].[index_id] AS [NonclusteredHashIndexIndexId],
				[ep].[value] AS [NonclusteredHashIndexDescription],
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
				) AS [NonclusteredHashIndexColumns],
				[i].[is_unique] AS [NonclusteredHashIndexIsUnique],
				[i].[is_unique_constraint] AS [NonclusteredHashIndexIsUniqueConstraint],
				[i].[is_primary_key] AS [NonclusteredHashIndexIsPrimaryKey],
				[i].[is_disabled] AS [NonclusteredHashIndexIsDisabled],
				[i].[has_filter] AS [NonclusteredHashIndexHasFilter],
				[i].[filter_definition] AS [NonclusteredHashIndexFilterDefinition],
				[hi].[bucket_count] AS [NonclusteredHashIndexBucketCount],
				[i].[data_space_id] AS [NonclusteredHashIndexDataSpaceId],
				[i].[ignore_dup_key] AS [NonclusteredHashIndexIgnoreDupKey],
				[i].[fill_factor] AS [NonclusteredHashIndexFillFactor],
				[i].[is_padded] AS [NonclusteredHashIndexIsPadded],
				[i].[is_hypothetical] AS [NonclusteredHashIndexIsHypothetical],
				[i].[is_ignored_in_optimization] AS [NonclusteredHashIndexIsIgnoredInOptimization],
				[i].[allow_row_locks] AS [NonclusteredHashIndexAllowRowLocks],
				[i].[allow_page_locks] AS [NonclusteredHashIndexAllowPageLocks],
				[i].[compression_delay] AS [NonclusteredHashIndexCompressionDelay],
				[i].[suppress_dup_key_messages] AS [NonclusteredHashIndexSuppressDupKeyMessages],
				[i].[auto_created] AS [NonclusteredHashIndexAutoCreated],
				[i].[optimize_for_sequential_key] AS [NonclusteredHashIndexOptimizeForSequentialKey]
			FROM
				[sys].[indexes] [i]
			LEFT JOIN
				[sys].[hash_indexes] [hi] ON [i].[object_id] = [hi].[object_id] AND [i].[index_id] = [hi].[index_id]
			LEFT JOIN
				[sys].[extended_properties] [ep] ON [ep].[class] = 7 AND [ep].[name] = N'MS_Description' AND [i].[object_id] = [ep].[major_id] AND [i].[index_id] = [ep].[minor_id]
			WHERE
				[i].[object_id] = [t].[object_id]
			AND
				[i].[type_desc] = N'NONCLUSTERED HASH'
			ORDER BY
				[i].[index_id] ASC
			FOR JSON PATH, INCLUDE_NULL_VALUES
		) AS [NonclusteredHashIndexes],
		(
			SELECT
				[fi].[unique_index_id] AS [FulltextIndexUniqueIndexId],
				(
					SELECT
						[fc].[name] AS [FulltextCatalogName],
						[fc].[is_default] AS [FulltextCatalogIsDefault],
						[fc].[is_accent_sensitivity_on] AS [FulltextCatalogIsAccentSensitivityOn],
						[fc].[is_importing] AS [FulltextCatalogIsImporting]
					FROM
						[sys].[fulltext_catalogs] [fc]
					WHERE
						[fc].[fulltext_catalog_id] = [fi].[fulltext_catalog_id] 
					FOR JSON PATH, INCLUDE_NULL_VALUES
				) AS [FulltextIndexCatalog],
				(
					SELECT
						COL_NAME([fic].[object_id], [fic].[column_id]) AS [ColumnName],
						COL_NAME([fic].[object_id], [fic].[type_column_id]) AS [TypeColumnName],
						[fl].[name] AS [LanguageName],
						[fic].[statistical_semantics] AS [StatisticalSemantics]
					FROM
						[sys].[fulltext_index_columns] [fic]
					LEFT JOIN
						[sys].[fulltext_languages] [fl] ON [fic].[language_id] = [fl].[lcid]
					WHERE
						[fic].[object_id] = [fi].[object_id]
					ORDER BY
						COLUMNPROPERTY([fic].[object_id], COL_NAME([fic].[object_id], [fic].[column_id]), N'ordinal') ASC
					FOR JSON PATH, INCLUDE_NULL_VALUES
				) AS [FulltextIndexColumns],
				(
					SELECT
						OBJECT_NAME([fif].[fragment_object_id]) AS [FulltextIndexFragmentName],
						[fif].[fragment_object_id] AS [FulltextIndexFragmentObjectId],
						[fif].[fragment_id] AS [FulltextIndexFragmentId],
						[fif].[timestamp] AS [FulltextIndexFragmentTimestamp],
						[fif].[status] AS [FulltextIndexFragmentStatus],
						[fif].[data_size] AS [FulltextIndexFragmentDataSize],
						[fif].[row_count] AS [FulltextIndexFragmentRowCount]
					FROM
						[sys].[fulltext_index_fragments] [fif]
					WHERE
						[fif].[table_id] = [fi].[object_id]
					ORDER BY
						[fif].[fragment_id] ASC
					FOR JSON PATH, INCLUDE_NULL_VALUES
				) AS [FulltextIndexFragments],
				[fi].[is_enabled] AS [FulltextIndexIsEnabled],
				[fi].[change_tracking_state_desc] AS [FulltextIndexChangeTrackingState],
				[fi].[has_crawl_completed] AS [FulltextIndexHasCrawlCompleted],
				[fi].[crawl_type_desc] AS [FulltextIndexCrawlType],
				[fi].[crawl_start_date] AS [FulltextIndexCrawlStartDate],
				[fi].[crawl_end_date] AS [FulltextIndexCrawlEndDate],
				[fi].[incremental_timestamp] AS [FulltextIndexIncrementalTimestamp],
				[fs].[name] AS [FulltextIndexStoplistName],
				(
					SELECT
						[fstp].[stopword] AS [Stopword],
						[fstp].[language] AS [Language]
					FROM
						[sys].[fulltext_stopwords] [fstp]
					WHERE
						[fstp].[stoplist_id] = [fi].[stoplist_id]
					ORDER BY
						[fstp].[stopword] ASC
					FOR JSON PATH, INCLUDE_NULL_VALUES
				) AS [FulltextIndexStoplistWords],
				[rspl].[name] AS [FulltextIndexPropertyListName],
				[fi].[data_space_id] AS [FulltextIndexDataSpaceId]
			FROM
				[sys].[fulltext_indexes] [fi]
			LEFT JOIN
				[sys].[fulltext_stoplists] [fs] ON [fi].[stoplist_id] = [fs].[stoplist_id]
			LEFT JOIN
				[sys].[registered_search_property_lists] [rspl] ON [fi].[property_list_id] = [rspl].[property_list_id]
			WHERE
				[fi].[object_id] = [t].[object_id]
			FOR JSON PATH, INCLUDE_NULL_VALUES
		) AS [FulltextIndexes]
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
				[trg].[object_id] AS [TriggerObjectId],
				OBJECT_DEFINITION([trg].[object_id]) AS [TriggerDefinition],
				[ep].[value] AS [TriggerDescription],
				[trg].[type_desc] AS [TriggerType],
				[trg].[parent_class_desc] AS [TriggerParentClass],
				[trg].[is_disabled] AS [TriggerIsDisabled],
				[trg].[is_not_for_replication] AS [TriggerIsNotForReplication],
				[trg].[is_instead_of_trigger] AS [TriggerIsInsteadOfTrigger],
				(
					SELECT
						[trge].[type_desc] AS [EventType],
						[trge].[is_first] AS [IsFirst],
						[trge].[is_last] AS [IsLast],
						[trge].[event_group_type_desc] AS [EventGroupType],
						[trge].[is_trigger_event] AS [IsTriggerEvent]
					FROM
						[sys].[trigger_events] [trge]
					WHERE
						[trge].[object_id] = [trg].[object_id]
					FOR JSON PATH, INCLUDE_NULL_VALUES
				) AS [TriggerEvents]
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
				) AS [StatisticColumns],
				[st].[auto_created] AS [StatisticAutoCreated],
				[st].[user_created] AS [StatisticUserCreated],
				[st].[no_recompute] AS [StatisticNoRecompute],
				[st].[has_filter] AS [StatisticHasFilter],
				[st].[filter_definition] AS [StatisticFilterDefinition],
				[st].[is_temporary] AS [StatisticIsTemporary],
				[st].[is_incremental] AS [StatisticIsIncremental],
				[st].[has_persisted_sample] AS [StatisticHasPersistedSample],
				[st].[stats_generation_method_desc] AS [StatisticGenerationMethod],
				[st].[auto_drop] AS [StatisticAutoDrop]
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
		COUNT(*) AS [StatisticsCount]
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
		) AS [TablePermissions],
		(
			SELECT
				[grantor].[name] AS [GrantorName],
				[dp].[state_desc] AS [StateDesc],
				[dp].[permission_name] AS [PermissionName],
				[grantee].[name] AS [GranteeName],
				COL_NAME([dp].[major_id], [dp].[minor_id]) AS [ColumnName]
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
				[dp].[minor_id] > 0
			ORDER BY 
				[GranteeName] ASC, 
				[dp].[state] ASC, 
				PermissionName ASC
			FOR JSON PATH, INCLUDE_NULL_VALUES
		) AS [ColumnPermissions]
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
),

/* ========== Internal tables ========== */
[cteInternalTables] AS (
	SELECT
		[t].[object_id] AS [ObjectId],
		(
			SELECT
				[it].[name] AS [InternalTableName],
				[it].[object_id] AS [InternalTableObjectId],
				OBJECT_SCHEMA_NAME([it].[object_id]) AS [InternalTableSchema],
				(
					SELECT
						[ac].[name] AS [ColumnName],
						[ac].[column_id] AS [ColumnId],
						[cteCDT].[DataType],
						COLUMNPROPERTY([ac].[object_id], [ac].[name], N'ordinal') AS [OrdinalPosition],
						[ac].[collation_name] AS [CollationName],
						[ac].[is_nullable] AS [IsNullable]
					FROM
						[sys].[all_columns] [ac]
					LEFT JOIN
						[cteColumnDataTypes] [cteCDT] ON [ac].[object_id] = [cteCDT].[ObjectId] AND [ac].[column_id] = [cteCDT].[ColumnId]
					WHERE
						[ac].[object_id] = [it].[object_id]
					ORDER BY
						[OrdinalPosition] ASC
					FOR JSON PATH, INCLUDE_NULL_VALUES
				) AS [InternalTableColumns],
				[it].[is_published] AS [InternalTableIsPublished],
				[it].[is_schema_published] AS [InternalTableIsSchemaPublished],
				[it].[internal_type_desc] AS [InternalTableType],
				[it].[parent_minor_id] AS [InternalTableParentMinorId],
				[it].[lob_data_space_id] AS [InternalTableLOBDataSpaceId],
				[it].[filestream_data_space_id] AS [InternalTableFilestreamDataSpaceId]
			FROM
				[sys].[internal_tables] [it]
			WHERE
				[it].[parent_id] = [t].[object_id]
			ORDER BY
				[it].[name] ASC
			FOR JSON PATH, INCLUDE_NULL_VALUES
		) AS [InternalTables]
	FROM
		[sys].[tables] [t]
),

/* ========== Filetable Metadata ========== */
[cteFileTableMetadata] AS (
	SELECT
		[f].[object_id] AS [ObjectId],
		[f].[is_enabled] AS [FiletableIsEnabled],
		[f].[directory_name] AS [FiletableDirectoryName],
		[f].[filename_collation_name] AS [FiletableFilenameCollation],
		(
			SELECT
				OBJECT_NAME([fsdo].[object_id]) AS [ObjectName],
				[fsdo].[object_id] AS [ObjectId],
				OBJECT_SCHEMA_NAME([fsdo].[object_id]) AS [ObjectSchema]
			FROM
				[sys].[filetable_system_defined_objects] [fsdo]
			WHERE
				[fsdo].[parent_object_id] = [f].[object_id] 
			ORDER BY
				[ObjectSchema] ASC,
				[ObjectName] ASC
			FOR JSON PATH, INCLUDE_NULL_VALUES
		) AS [FiletableSystemDefinedObjects]
	FROM
		[sys].[filetables] [f]
),

/* ========== External Table Metadata ========== */
[cteExternalTableMetadata] AS (
	SELECT
		[t].[object_id] AS [ObjectId],
		(
			SELECT
				(
					SELECT
						COL_NAME([etc].[object_id], [etc].[column_id]) AS [ColumnName],
						[etc].[partition_column_ordinal] AS [PartitionColumnOrdinal],
						[etc].[hash_column_ordinal] AS [HashColumnOrdinal],
						[etpc].[ordinal_id] AS [OrdinalId]
					FROM
						[sys].[external_table_columns] [etc]
					LEFT JOIN
						[sys].[external_table_partitioning_columns] [etpc] ON [etc].[object_id] = [etpc].[object_id] AND [etc].[column_id] = [etpc].[column_id]
					WHERE
						[etc].[object_id] = [t].[object_id]
					ORDER BY
						COLUMNPROPERTY([etc].[object_id], COL_NAME([etc].[object_id], [etc].[column_id]), N'ordinal') ASC
					FOR JSON PATH, INCLUDE_NULL_VALUES
				) AS [ExternalTableColumnMetadata],
				(
					SELECT
						[eds].[name] AS [DataSourceName],
						[eds].[location] AS [DataSourceLocation],
						[eds].[type_desc] AS [DataSourceType],
						[eds].[credential_id] AS [DataSourceCredentialId],
						[eds].[connection_options] AS [DataSourceConnectionOptions],
						[eds].[pushdown] AS [DataSourcePushdown],
						[eds].[resource_manager_location] AS [ResourceManagerLocation], -- External Data Source Type = HADOOP
						[eds].[database_name] AS [DatabaseName], -- External Data Source Type = RDBMS or SHARED_MAP_NAME.
						[eds].[shard_map_name] AS [ShardMapName] -- External Data Source Type = SHARED_MAP_NAME
					FROM
						[sys].[external_data_sources] [eds]
					WHERE
						[eds].[data_source_id] = [et].[data_source_id]
					ORDER BY
						[eds].[name] ASC
					FOR JSON PATH, INCLUDE_NULL_VALUES
				) AS [ExternalTableDataSource],
				(
					SELECT
						[eff].[name] AS [FileFormatName],
						[eff].[format_type] AS [FileFormatFormatType],
						[eff].[field_terminator] AS [FileFormatFieldTerminator],
						[eff].[string_delimiter] AS [FileFormatStringDelimiter],
						[eff].[date_format] AS [FileFormatDateFormat],
						[eff].[use_type_default] AS [FileFormatUseTypeDefault],
						[eff].[serde_method] AS [FileFormatSerdeMethod],
						[eff].[row_terminator] AS [FileFormatRowTerminator],
						[eff].[encoding] AS [FileFormatEncoding],
						[eff].[data_compression] AS [FileFormatDataCompression],
						[eff].[first_row] AS [FileFormatFirstRow],
						[eff].[parser_version] AS [FileFormatParserVersion]
					FROM
						[sys].[external_file_formats] [eff]
					WHERE
						[eff].[file_format_id] = [et].[file_format_id]
					ORDER BY
						[eff].[name] ASC
					FOR JSON PATH, INCLUDE_NULL_VALUES
				) AS [ExternalTableFileFormat], -- External Data Source Type = HADOOP
				[et].[location] AS [ExternalTableLocation], -- External Data Source Type = HADOOP
				[et].[reject_type] AS [ExternalTableRejectType], -- External Data Source Type = HADOOP
				[et].[reject_value] AS [ExternalTableRejectValue], -- External Data Source Type = HADOOP
				[et].[reject_sample_value] AS [ExternalTableRejectSampleValue], -- External Data Source Type = HADOOP
				[et].[distribution_desc] AS [ExternalTableDistribution], -- External Data Source Type = SHARD_MAP_MANAGER
				[et].[sharding_col_id] AS [ExternalTableShardingColId], -- External Data Source Type = SHARD_MAP_MANAGER
				[et].[remote_schema_name] AS [ExternalTableRemoteSchemaName], -- External Data Source Type = SHARD_MAP_MANAGER
				[et].[remote_object_name] AS [ExternalTableRemoteObjectName], -- External Data Source Type = SHARD_MAP_MANAGER
				[et].[rejected_row_location] AS [ExternalTableRejectedRowLocation],
				[et].[table_options] AS [ExternalTableTableOptions],
				[et].[partition_desc] AS [ExternalTablePartitionType]
			FROM
				[sys].[external_tables] [et]
			WHERE
				[et].[object_id] = [t].[object_id] 
			FOR JSON PATH, INCLUDE_NULL_VALUES
		) AS [ExternalTableMetadata]
	FROM
		[sys].[tables] [t]
	WHERE
		[t].[is_external] = 1
),

/* ========== Ledger Table Metadata ========== */
[cteLedgerHistory] AS (
	SELECT
		[t].[object_id] AS [ObjectId],
		(
			SELECT
				[lth].[schema_name] AS [SchemaName], -- Included, because schema could change.
				[lth].[table_name] AS [TableName], -- Included, because table name could change.
				[lth].[ledger_view_schema_name] AS [LedgerViewSchemaName], -- Included, because schema could change.
				[lth].[ledger_view_name] AS [LedgerViewName], -- Included, because view name could change.
				[lth].[operation_type_desc] AS [OperationType],
				[lth].[transaction_id] AS [TransactionId],
				[lth].[sequence_number] AS [SequenceNumber],
				[dlt].[block_id] AS [BlockId],
				[dlt].[transaction_ordinal] AS [TransactionOrdinal],
				[dlt].[commit_time] AS [CommitTime],
				[dlt].[principal_name] AS [PrincipalName],
				[dlt].[table_hashes] AS [TableHashes]
			FROM 
				[sys].[ledger_table_history] [lth]
			LEFT JOIN
				[sys].[database_ledger_transactions] [dlt] ON [lth].[transaction_id] = [dlt].[transaction_id]
			WHERE
				[lth].[object_id] = [t].[object_id]
			ORDER BY
				[dlt].[commit_time] ASC,
				[lth].[transaction_id] ASC,
				[lth].[sequence_number] ASC 
			FOR JSON PATH, INCLUDE_NULL_VALUES
		) AS [LedgerTableHistory],
		(
			SELECT
				[lch].[column_name] AS [ColumnName], -- Included, because column name could change.
				[lch].[column_id] AS [ColumnId],
				[lch].[operation_type_desc] AS [OperationType],
				[lch].[transaction_id] AS [TransactionId],
				[lch].[sequence_number] AS [SequenceNumber]
			FROM 
				[sys].[ledger_column_history] [lch]
			LEFT JOIN
				[sys].[database_ledger_transactions] [dlt] ON [lch].[transaction_id] = [dlt].[transaction_id]
			WHERE
				[lch].[object_id] = [t].[object_id]
			ORDER BY
				[dlt].[commit_time] ASC,
				[lch].[transaction_id] ASC,
				[lch].[sequence_number] ASC
			FOR JSON PATH, INCLUDE_NULL_VALUES
		) AS [LedgerColumnHistory]
	FROM
		[sys].[tables] [t]
),

/* ========== Security Predicates ========== */
[cteSecurityPredicates] AS (
	SELECT
		[t].[object_id] AS [ObjectId],
		(
			SELECT
				[sp].[name] AS [SecurityPolicyName],
				[sp].[object_id] AS [SecurityPolicyObjectId],
				[spre].[security_predicate_id] AS [SecurityPredicateId],
				[spre].[predicate_definition] AS [SecurityPredicateDefinition],
				[spre].[predicate_type_desc] AS [SecurityPredicateType],
				[spre].[operation_desc] AS [SecurityPredicateOperation],
				[sp].[is_enabled] AS [SecurityPolicyIsEnabled],
				[sp].[is_not_for_replication] AS [SecurityPolicyIsNotForReplication],
				[sp].[uses_database_collation] AS [SecurityPolicyUsesDatabaseCollation],
				[sp].[is_schema_bound] AS [SecurityPolicyIsSchemaBound]
			FROM
				[sys].[security_predicates] [spre]
			LEFT JOIN
				[sys].[security_policies] [sp] ON [spre].[object_id] = [sp].[object_id]
			WHERE
				[spre].[target_object_id] = [t].[object_id]
			ORDER BY
				[spre].[security_predicate_id] ASC
			FOR JSON PATH, INCLUDE_NULL_VALUES
		) AS [SecurityPredicates]
	FROM
		[sys].[tables] [t]
)

SELECT
	[t].[name] AS [TableName], 
	[t].[object_id] AS [ObjectId],
	[s].[name] AS [SchemaName], 
	[t].[type_desc] AS [Type],
	[t].[is_ms_shipped] AS [IsMsShipped],
	[t].[create_date] AS [CreatedOn], 
	[t].[modify_date] AS [LastModifiedOn], 
	[ep].[value] AS [Description],
	CASE
		WHEN [t].[principal_id] IS NULL
			THEN [dps].[name]
		ELSE
			[dp].[name]
	END AS [OwningPrincipal],
	[cteRC].[RowCount],
	/* ========== Columns ========== */
	[cteC].[Columns],
	[t].[max_column_id_used] AS [MaxColumnIdUsed],
	COALESCE([cteCS].[TotalColumnCount], 0) AS [TotalColumnCount],
	CASE
		WHEN [cteCS].[ComputedColumnCount] > 0 
			THEN CAST(1 AS bit)
		ELSE
			CAST(0 AS bit)
	END AS [HasComputedColumns],
	[cteCS].[ComputedColumnCount],
	CASE
		WHEN [cteCS].[HiddenColumnCount] > 0 
			THEN CAST(1 AS bit)
		ELSE
			CAST(0 AS bit)
	END AS [HasHiddenColumns],
	[cteCS].[HiddenColumnCount],
	CASE
		WHEN [cteCS].[MaskedColumnCount] > 0 
			THEN CAST(1 AS bit)
		ELSE
			CAST(0 AS bit)
	END AS [HasMaskedColumns],
	[cteCS].[MaskedColumnCount],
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
	CASE
		WHEN [cteFK].[ForeignKeys] IS NOT NULL
			THEN CAST(1 AS bit)
		ELSE
			CAST(0 AS bit)
	END AS [HasForeignKey],
	[cteFK].[ForeignKeys],
	/* ========== Constraints ========== */
	CASE
		WHEN [cteCC].[CheckConstraints] IS NOT NULL
			THEN CAST(1 AS bit)
		ELSE
			CAST(0 AS bit)
	END AS [HasCheckConstraints],
	[cteCC].[CheckConstraints],
	CASE
		WHEN [cteDC].[DefaultConstraints] IS NOT NULL
			THEN CAST(1 AS bit)
		ELSE
			CAST(0 AS bit)
	END AS [HasDefaultConstraints],
	[cteDC].[DefaultConstraints],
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
	CASE
		WHEN [cteI].[NonclusteredHashIndexes] IS NOT NULL
			THEN CAST(1 AS bit)
		ELSE
			CAST(0 AS bit)
	END AS [HasNonclusteredHashIndex],
	[cteI].[NonclusteredHashIndexes],
	CASE
		WHEN [cteI].[FulltextIndexes] IS NOT NULL
			THEN CAST(1 AS bit)
		ELSE
			CAST(0 AS bit)
	END AS [HasFulltextIndex],
	[cteI].[FulltextIndexes],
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
	CASE
		WHEN [cteSC].[StatisticsCount] > 0
			THEN CAST(1 AS bit)
		ELSE
			CAST(0 AS bit)
	END AS [HasStatistics],
	[cteSC].[StatisticsCount],
	[cteS].[Statistics],
	/* ========== Dependencies ========== */
	[cteRfO].[ReferencingObjects],
	[cteRfdO].[ReferencedObjects],
	/* ========== Permissions ========== */
	[cteP].[TablePermissions],
	[cteP].[ColumnPermissions],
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
    (1.0 * ISNULL([cteTPag].[DataPages], 0) * 8) / 1024 / 1024 AS [DataSizeGB],
	/* ========== Internal Tables ========== */
	CASE
		WHEN [cteIT].[InternalTables] IS NOT NULL
			THEN CAST(1 AS bit)
		ELSE
			CAST(0 AS bit)
	END AS [HasInternalTables],
	[cteIT].[InternalTables],
	/* ========== File Table Metadata ========== */
	[t].[is_filetable] AS [IsFiletable],
	[cteFTM].[FiletableIsEnabled],
	[cteFTM].[FiletableDirectoryName],
	[cteFTM].[FiletableFilenameCollation],
	[cteFTM].[FiletableSystemDefinedObjects],
	/* ========== Graph Table Metadata ========== */
	CASE
		WHEN [t].[is_node] = 1 OR [t].[is_edge] = 1
			THEN CAST(1 AS bit)
		ELSE
			CAST(0 AS bit)
	END AS [IsGraphTable],
	[t].[is_node] AS [IsNode],
	[t].[is_edge] AS [IsEdge],
	/* ========== Change Tracking ========== */
	CASE
		WHEN [ctt].[object_id] IS NOT NULL
			THEN CAST(1 AS bit)
		ELSE
			CAST(0 AS bit)
	END AS [IsChangeTrackingTable],
	[ctt].[is_track_columns_updated_on] AS [IsTrackColumnsUpdatedOn],
	[ctt].[min_valid_version] AS [MinValidVersion],
	[ctt].[begin_version] AS [BeginVersion],
	[ctt].[cleanup_version] AS [CleanupVersion],
	/* ========== Temporal Table Metadata ========== */
	[t].[temporal_type_desc] AS [TemporalType],
	[t].[history_table_id] AS [HistoryTableId],
	OBJECT_SCHEMA_NAME([t].[history_table_id]) AS [HistoryTableSchema],
	OBJECT_NAME([t].[history_table_id]) AS [HistoryTableName],
	[t].[history_retention_period] AS [HistoryRetentionPeriod],
	[t].[history_retention_period_unit_desc] AS [HistoryRetentionPeriodUnit],
	/* ========== Period ========== */
	[p].[name] AS [PeriodName],
	[p].[period_type_desc] AS [PeriodType],
	COL_NAME([p].[object_id], [p].[start_column_id]) AS [StartColumn],
	COL_NAME([p].[object_id], [p].[end_column_id]) AS [EndColumn],
	/* ========== External Table Metadata ========== */
	[t].[is_external] AS [IsExternalTable],
	[cteETM].[ExternalTableMetadata],
	/* ========== Ledger Table Metadata ========== */
	CASE
		WHEN [t].[ledger_type] <> 0
			THEN CAST(1 AS bit)
		ELSE
			CAST(0 AS bit)
	END AS [IsLedgerTable],
	[t].[ledger_type_desc] AS [LedgerType],
	[t].[is_dropped_ledger_table] AS [IsDroppedLedgerTable],
	[t].[ledger_view_id] AS [LedgerViewId],
	OBJECT_SCHEMA_NAME([t].[ledger_view_id]) AS [LedgerViewSchema],
	OBJECT_NAME([t].[ledger_view_id]) AS [LedgerViewName],
	[cteLH].[LedgerTableHistory],
	[cteLH].[LedgerColumnHistory],
	/* ========== Security Predicates ========== */
	[cteSP].[SecurityPredicates],
	/* ========== Other ========== */
	[t].[is_published] AS [IsPublished], 
	[t].[is_schema_published] AS [IsSchemaPublished],
	[t].[lob_data_space_id] AS [LobDataSpaceId],
	[t].[uses_ansi_nulls] AS [UsesAnsiNulls], 
	[t].[is_replicated] AS [IsReplicated], 
	[t].[has_replication_filter] AS [HasReplicationFilter],
	[t].[durability_desc] AS [Durability], 
	[t].[lock_escalation_desc] AS [LockEscalation],
	[t].[lock_on_bulk_load] AS [LockOnBulkLoad],
	[t].[is_memory_optimized] AS [IsMemoryOptimized],
	[t].[is_tracked_by_cdc] AS [IsTrackedByCdc],
	[t].[is_merge_published] AS [IsMergePublished],
	[t].[is_sync_tran_subscribed] AS [IsSyncTranSubscribed],
	[t].[text_in_row_limit] AS [TextInRowLimit],
	[t].[large_value_types_out_of_row] AS [LargeValueTypesOutOfRow],
	[t].[has_unchecked_assembly_data] AS [HasUncheckedAssemblyData],
	[t].[is_remote_data_archive_enabled] AS [IsRemoteDataArchiveEnabled],
	[t].[filestream_data_space_id] AS [FilestreamDataSpaceId],
	[t].[data_retention_period] AS [DataRetentionPeriod],
	[t].[data_retention_period_unit_desc] AS [DataRetentionPeriodUnit]
FROM
	[sys].[tables] [t]
LEFT JOIN
	[sys].[schemas] [s] ON [t].[schema_id] = [s].[schema_id]
LEFT JOIN
	[sys].[database_principals] [dp] ON [t].[principal_id] = [dp].[principal_id]
LEFT JOIN
	[sys].[database_principals] [dps] ON [s].[principal_id] = [dps].[principal_id]
LEFT JOIN
	[sys].[extended_properties] [ep] ON [ep].[class] = 1 AND [ep].[minor_id] = 0 AND [ep].[name] = N'MS_Description' AND [t].[object_id] = [ep].[major_id]
LEFT JOIN
	[cteColumnStats] [cteCS] ON [t].[object_id] = [cteCS].[ObjectId]
LEFT JOIN
	[cteColumns] [cteC] ON [t].[object_id] = [cteC].[ObjectId]
LEFT JOIN
	[cteRowCount] [cteRC] ON [t].[object_id] = [cteRC].[ObjectId]
LEFT JOIN
	[ctePrimaryKey] [ctePK] ON [t].[object_id] = [ctePK].[ObjectId]
LEFT JOIN
	[cteUniqueConstraint] [cteUC] ON [t].[object_id] = [cteUC].[ObjectId]
LEFT JOIN
	[cteForeignKeys] [cteFK] ON [t].[object_id] = [cteFK].[ObjectId]
LEFT JOIN
	[cteCheckConstraints] [cteCC] ON [t].[object_id] = [cteCC].[ObjectId]
LEFT JOIN
	[cteDefaultConstraints] [cteDC] ON [t].[object_id] = [cteDC].[ObjectId]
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
	[cteTablePages] [cteTPag] ON [t].[object_id] = [cteTPag].[ObjectId]
LEFT JOIN
	[cteInternalTables] [cteIT] ON [t].[object_id] = [cteIT].[ObjectId]
LEFT JOIN
	[cteFileTableMetadata] [cteFTM] ON [t].[object_id] = [cteFTM].[ObjectId]
LEFT JOIN
	[sys].[change_tracking_tables] [ctt] ON [t].[object_id] = [ctt].[object_id]
LEFT JOIN
	[sys].[periods] [p] ON [t].[object_id] = [p].[object_id]
LEFT JOIN
	[cteExternalTableMetadata] [cteETM] ON [t].[object_id] = [cteETM].[ObjectId]
LEFT JOIN
	[cteLedgerHistory] [cteLH] ON [t].[object_id] = [cteLH].[ObjectId]
LEFT JOIN
	[cteSecurityPredicates] [cteSP] ON [t].[object_id] = [cteSP].[ObjectId]
ORDER BY
	[SchemaName] ASC,
	[TableName] ASC;