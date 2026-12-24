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
--				column in the specified table or view. 
--				Columns with unsupported data types, 
--				including xml, text, ntext, image, and 
--				CLR user-defined types, are excluded.
-- =============================================
CREATE OR ALTER PROCEDURE [dbo].[uspGetDistinctValueCounts]
(
	@SchemaName sysname,
	@Name sysname
)
AS
BEGIN	
	SET NOCOUNT ON;

	IF @SchemaName IS NULL BEGIN
		;THROW 50000, N'No schema provided.', 1;
	END
	ELSE IF @Name IS NULL BEGIN
		;THROW 50000, N'No table or view provided.', 1;
	END

	DECLARE @QuotedDatabaseName nvarchar(258) = QUOTENAME(DB_NAME());
	DECLARE @QuotedSchema nvarchar(258) = QUOTENAME(@SchemaName);
	DECLARE @SchemaId int = SCHEMA_ID(@SchemaName);
	DECLARE @QuotedName nvarchar(517) = @QuotedSchema + N'.' + QUOTENAME(@Name);
	DECLARE @ObjectId int = OBJECT_ID(@QuotedName);
	DECLARE 
		@Type char(2),
		@TypeDescription nvarchar(60);

	SELECT
		@Type = [ao].[type],
		@TypeDescription = [ao].[type_desc]
	FROM
		[sys].[all_objects] [ao]
	WHERE
		[ao].[object_id] = @ObjectId;

	
	IF @SchemaId IS NULL BEGIN
		DECLARE @SchemaError nvarchar(1024) = N'The schema ' + @QuotedSchema + N' does not exist in the database ' + @QuotedDatabaseName + N'.';
		THROW 50000, @SchemaError, 1;
	END
	ELSE IF @ObjectId IS NULL BEGIN
		DECLARE @ObjectError nvarchar(1024) = N'The table or view ' + @QuotedName + N' does not exist in the database ' + @QuotedDatabaseName + N'.';
		THROW 50000, @ObjectError, 1;
	END
	ELSE IF @Type NOT IN (N'U', N'V') BEGIN
		DECLARE @TypeError nvarchar(1024) = N'The specified object must be a user table or view. Current object type: ' + @TypeDescription;
		THROW 50000, @TypeError, 1;
	END
	ELSE BEGIN
		DECLARE @SqlCommand nvarchar(max);

		SELECT 
			@SqlCommand =
			N'WITH [cteDistinctCounts] AS (' + CHAR(13) + CHAR(10) +
			STRING_AGG(
				CHAR(9) + CAST(N'SELECT ' AS nvarchar(max)) + CHAR(13) + CHAR(10) +
				CHAR(9) + CHAR(9) + N'N''' + REPLACE([ac].[name], N'''', N'''''') + N''' AS [ColumnName],' + CHAR(13) + CHAR(10) +
				CHAR(9) + CHAR(9) + CAST(COLUMNPROPERTY([ac].[object_id], [ac].[name], N'Ordinal') AS nvarchar(128)) + N' AS [OrdinalPosition],' + CHAR(13) + CHAR(10) +
				CHAR(9) + CHAR(9) + N'(SELECT COUNT_BIG(DISTINCT ' + QUOTENAME([ac].[name]) + N') FROM ' + @QuotedName + N') AS [DistinctCount]',
				CHAR(13) + CHAR(10) +
				CHAR(13) + CHAR(10) +
				CHAR(9) + N'UNION ALL' + CHAR(13) + CHAR(10) +
				CHAR(13) + CHAR(10)
			) + CHAR(13) + CHAR(10) +
			N')' + CHAR(13) + CHAR(10) +
			CHAR(13) + CHAR(10) +
			N'SELECT' + CHAR(13) + CHAR(10) +
			CHAR(9) + N'[ColumnName],' + CHAR(13) + CHAR(10) +
			CHAR(9) + N'[OrdinalPosition],' + CHAR(13) + CHAR(10) +
			CHAR(9) + N'[DistinctCount]' + CHAR(13) + CHAR(10) +
			N'FROM' + CHAR(13) + CHAR(10) + 
			CHAR(9) + N'[cteDistinctCounts]' + CHAR(13) + CHAR(10) +
			N'ORDER BY' + CHAR(13) + CHAR(10) + 
			CHAR(9) + N'[OrdinalPosition] ASC;'
		FROM
			[sys].[all_columns] [ac]
		WHERE
			[ac].[object_id] = @ObjectId
		AND
			[ac].[system_type_id] NOT IN (34, 35, 99, 240, 241);

		EXEC [sys].[sp_executesql] @SqlCommand;
	END;
END;
GO



-- =============================================
-- MS_Description for procedure and its parameters: dbo.uspGetDistinctValueCounts
-- =============================================

-- Description for procedure
EXEC [sys].[sp_addextendedproperty]
     @name = N'MS_Description',
     @value = N'Returns the number of distinct, non-NULL values for each supported column in the specified table or view. Columns with unsupported data types, including xml, text, ntext, image, and CLR user-defined types, are excluded.',
     @level0type = N'SCHEMA', @level0name = N'dbo',
     @level1type = N'PROCEDURE', @level1name = N'uspGetDistinctValueCounts';
GO

-- Description for parameter: @SchemaName
EXEC [sys].[sp_addextendedproperty]
     @name = N'MS_Description',
     @value = N'The name of the schema containing the table or view.',
     @level0type = N'SCHEMA', @level0name = N'dbo',
     @level1type = N'PROCEDURE', @level1name = N'uspGetDistinctValueCounts',
     @level2type = N'PARAMETER', @level2name = N'@SchemaName';
GO

-- Description for parameter: @Name
EXEC [sys].[sp_addextendedproperty]
     @name = N'MS_Description',
     @value = N'The name of the table or view.',
     @level0type = N'SCHEMA', @level0name = N'dbo',
     @level1type = N'PROCEDURE', @level1name = N'uspGetDistinctValueCounts',
     @level2type = N'PARAMETER', @level2name = N'@Name';
GO