USE [DatabaseName];
GO

SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
-- =============================================
-- Author:		Artur Sanin
-- Create date: 2026-12-20
-- Description:	Returns the distinct values of a 
--				specified column from the specified table 
--				or view. Optionally limits the number 
--				of values returned.
-- =============================================
CREATE OR ALTER PROCEDURE [dbo].[uspGetDistinctValues]
(
	@SchemaName sysname,
	@Name sysname,
	@ColumnName sysname,
	@Rows bigint
)
AS
BEGIN	
	SET NOCOUNT ON;

	IF @SchemaName IS NULL BEGIN
		;THROW 50000, N'No schema provided.', 1;
	END
	ELSE IF @Name IS NULL BEGIN
		;THROW 50000, N'No table or view name provided.', 1;
	END
	ELSE IF @ColumnName IS NULL BEGIN
		;THROW 50000, N'No column name provided.', 1;
	END

	DECLARE @QuotedDatabaseName nvarchar(258) = QUOTENAME(DB_NAME());
	DECLARE @QuotedSchema nvarchar(258) = QUOTENAME(@SchemaName);
	DECLARE @SchemaId int = SCHEMA_ID(@SchemaName);
	DECLARE @QuotedName nvarchar(517) = @QuotedSchema + N'.' + QUOTENAME(@Name);
	DECLARE @ObjectId int = OBJECT_ID(@QuotedName);
	DECLARE @QuotedColumn nvarchar(258) = QUOTENAME(@ColumnName);
	DECLARE @ColumnId int = COLUMNPROPERTY(@ObjectId, @ColumnName, 'ColumnId');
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
		DECLARE @SchemaNameError nvarchar(512) = N'The schema ' + @QuotedSchema + N' does not exist in the database ' + @QuotedDatabaseName + N'.';
		THROW 50000, @SchemaNameError, 1;
	END
	ELSE IF @ObjectId IS NULL BEGIN
		DECLARE @ObjectError nvarchar(512) = N'The object ' + @QuotedName + N' does not exist in the database ' + @QuotedDatabaseName + N'.';
		THROW 50000, @ObjectError, 1;
	END
	ELSE IF @Type NOT IN (N'U', N'V') BEGIN
		DECLARE @TypeError nvarchar(512) = N'The specified object must be a user table or view. Current object type: ' + @TypeDescription;
		THROW 50000, @TypeError, 1;
	END
	ELSE IF @ColumnId IS NULL BEGIN
		DECLARE @ColumnNameError nvarchar(512) = N'The column ' + QUOTENAME(@ColumnName) + N' does not exist in ' + @QuotedName + N'.';
		THROW 50000, @ColumnNameError, 1;
	END
	ELSE IF @Rows IS NOT NULL AND @Rows <= 0 BEGIN
		;THROW 50000, N'The number of rows returned must be greater than 0.', 1;
	END
	ELSE BEGIN
		DECLARE @SqlCommand nvarchar(max) = N'';

		SET @SqlCommand =
			CAST(N'SELECT DISTINCT' AS nvarchar(128)) + CASE WHEN @Rows IS NULL THEN N'' ELSE N' TOP (' + CAST(@Rows AS nvarchar(128)) + N')' END + CHAR(13) + CHAR(10) +
			CHAR(9) + @QuotedColumn + N' AS [DistinctValues]' + CHAR(13) + CHAR(10) +
			N'FROM' + CHAR(13) + CHAR(10) + 
			CHAR(9) + @QuotedName + CHAR(13) + CHAR(10) +
			N'ORDER BY' + CHAR(13) + CHAR(10) +
			CHAR(9) + @QuotedColumn + N' ASC;'

		EXEC [sys].[sp_executesql] @SqlCommand;
	END;
END;
GO



-- =============================================
-- MS_Description for procedure and its parameters: dbo.uspGetDistinctValues
-- =============================================

-- Description for procedure
EXEC [sys].[sp_addextendedproperty]
     @name = N'MS_Description',
     @value = N'Returns the distinct values of a specified column from the specified table or view. Optionally limits the number of values returned.',
     @level0type = N'SCHEMA', @level0name = N'dbo',
     @level1type = N'PROCEDURE', @level1name = N'uspGetDistinctValues';
GO

-- Description for parameter: @SchemaName
EXEC [sys].[sp_addextendedproperty]
     @name = N'MS_Description',
     @value = N'The name of the schema containing the table or view.',
     @level0type = N'SCHEMA', @level0name = N'dbo',
     @level1type = N'PROCEDURE', @level1name = N'uspGetDistinctValues',
     @level2type = N'PARAMETER', @level2name = N'@SchemaName';
GO

-- Description for parameter: @Name
EXEC [sys].[sp_addextendedproperty]
     @name = N'MS_Description',
     @value = N'The name of the table or view.',
     @level0type = N'SCHEMA', @level0name = N'dbo',
     @level1type = N'PROCEDURE', @level1name = N'uspGetDistinctValues',
     @level2type = N'PARAMETER', @level2name = N'@Name';
GO

-- Description for parameter: @ColumnName
EXEC [sys].[sp_addextendedproperty]
     @name = N'MS_Description',
     @value = N'The name of the column whose distinct values are returned.',
     @level0type = N'SCHEMA', @level0name = N'dbo',
     @level1type = N'PROCEDURE', @level1name = N'uspGetDistinctValues',
     @level2type = N'PARAMETER', @level2name = N'@ColumnName';
GO

-- Description for parameter: @Rows
EXEC [sys].[sp_addextendedproperty]
     @name = N'MS_Description',
     @value = N'The maximum number of distinct values to return. Must be greater than 0. If NULL, all distinct values are returned.',
     @level0type = N'SCHEMA', @level0name = N'dbo',
     @level1type = N'PROCEDURE', @level1name = N'uspGetDistinctValues',
     @level2type = N'PARAMETER', @level2name = N'@Rows';
GO