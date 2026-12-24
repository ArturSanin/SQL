USE [DatabaseName];
GO

SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
-- =============================================
-- Author:		Artur Sanin
-- Create date: 2026-12-21
-- Description: Returns the number of distinct, 
--				non-NULL values for each supported 
--				column in all user tables and views 
--				in the current database. Columns with 
--				unsupported data types, including xml, 
--				text, ntext, image, and CLR-based 
--				types, are excluded.
-- =============================================
CREATE OR ALTER PROCEDURE [dbo].[uspGetAllDistinctValueCounts]
AS
BEGIN	
	SET NOCOUNT ON;

	DECLARE @SqlCommand nvarchar(max);

	SELECT 
		@SqlCommand =
		N'WITH [cteDistinctCounts] AS (' + CHAR(13) + CHAR(10) +
		STRING_AGG(
			CHAR(9) + CAST(N'SELECT ' AS nvarchar(max)) + CHAR(13) + CHAR(10) +
			CHAR(9) + CHAR(9) + N'N''' + REPLACE(SCHEMA_NAME([ao].[schema_id]), N'''', N'''''') COLLATE DATABASE_DEFAULT + N''' AS [SchemaName],' + CHAR(13) + CHAR(10) +
			CHAR(9) + CHAR(9) + N'N''' + REPLACE([ao].[name], N'''', N'''''') COLLATE DATABASE_DEFAULT + N''' AS [ObjectName],' + CHAR(13) + CHAR(10) +
			CHAR(9) + CHAR(9) + N'N''' + REPLACE([ao].[type_desc], N'''', N'''''') COLLATE DATABASE_DEFAULT + N''' AS [ObjectType],' + CHAR(13) + CHAR(10) +
			CHAR(9) + CHAR(9) + N'N''' + REPLACE([ac].[name], N'''', N'''''') COLLATE DATABASE_DEFAULT + N''' AS [ColumnName],' + CHAR(13) + CHAR(10) +
			CHAR(9) + CHAR(9) + CAST(COLUMNPROPERTY([ac].[object_id], [ac].[name], N'Ordinal') AS nvarchar(128)) + N' AS [OrdinalPosition],' + CHAR(13) + CHAR(10) +
			CHAR(9) + CHAR(9) + N'(SELECT COUNT_BIG(DISTINCT ' + QUOTENAME([ac].[name]) + N') FROM ' + QUOTENAME(SCHEMA_NAME([ao].[schema_id])) + N'.' + QUOTENAME([ao].[name]) + N') AS [DistinctCount]',
			CHAR(13) + CHAR(10) +
			CHAR(13) + CHAR(10) +
			CHAR(9) + N'UNION ALL' + CHAR(13) + CHAR(10) +
			CHAR(13) + CHAR(10)
		) + CHAR(13) + CHAR(10) +
		N')' + CHAR(13) + CHAR(10) +
		CHAR(13) + CHAR(10) +
		N'SELECT' + CHAR(13) + CHAR(10) +
		CHAR(9) + N'[SchemaName],' + CHAR(13) + CHAR(10) +
		CHAR(9) + N'[ObjectName],' + CHAR(13) + CHAR(10) +
		CHAR(9) + N'[ObjectType],' + CHAR(13) + CHAR(10) +
		CHAR(9) + N'[ColumnName],' + CHAR(13) + CHAR(10) +
		CHAR(9) + N'[OrdinalPosition],' + CHAR(13) + CHAR(10) +
		CHAR(9) + N'[DistinctCount]' + CHAR(13) + CHAR(10) +
		N'FROM' + CHAR(13) + CHAR(10) + 
		CHAR(9) + N'[cteDistinctCounts]' + CHAR(13) + CHAR(10) +
		N'ORDER BY' + CHAR(13) + CHAR(10) + 
		CHAR(9) + N'[SchemaName] ASC,' + CHAR(13) + CHAR(10) +
		CHAR(9) + N'[ObjectName] ASC,' + CHAR(13) + CHAR(10) +
		CHAR(9) + N'[OrdinalPosition] ASC;'
	FROM
		[sys].[all_columns] [ac]
	LEFT JOIN
		[sys].[all_objects] [ao] ON [ac].[object_id] = [ao].[object_id]
	WHERE
		[ao].[type] IN (N'U', N'V')
	AND
		[ac].[system_type_id] NOT IN (34, 35, 99, 240, 241);

	EXEC [sys].[sp_executesql] @SqlCommand;
END;
GO



-- =============================================
-- MS_Description for procedure and its parameters: dbo.uspGetAllDistinctValueCounts
-- =============================================

-- Description for procedure
EXEC [sys].[sp_addextendedproperty]
     @name = N'MS_Description',
     @value = N'Returns the number of distinct, non-NULL values for each supported column in all user tables and views in the current database. Columns with unsupported data types, including xml, text, ntext, image, and CLR-based types, are excluded.',
     @level0type = N'SCHEMA', @level0name = N'dbo',
     @level1type = N'PROCEDURE', @level1name = N'uspGetAllDistinctValueCounts';
GO