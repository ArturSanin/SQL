USE [DatabaseName];
GO

SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
-- =============================================
-- Author:		Artur Sanin
-- Create date: 2026-12-21
-- Description:	Returns the number of distinct, 
--				non-NULL values in a specified column 
--				of a table or view.
-- =============================================
CREATE OR ALTER PROCEDURE [dbo].[uspGetDistinctValueCount]
(
	@SchemaName sysname,
	@Name sysname,
	@ColumnName sysname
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
	ELSE IF @ColumnName IS NULL BEGIN
		;THROW 50000, N'No column provided.', 1;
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
	ELSE IF @ColumnId IS NULL BEGIN
		DECLARE @ColumnError nvarchar(1024) = N'The column ' + QUOTENAME(@ColumnName) + N' does not exist in ' + @QuotedName + N'.';
		THROW 50000, @ColumnError, 1;
	END
	ELSE BEGIN
		DECLARE @SqlCommand nvarchar(max);

		SET @SqlCommand =
			CAST(N'SELECT' AS nvarchar(max)) + CHAR(13) + CHAR(10) +
			CHAR(9) + N'COUNT_BIG(DISTINCT ' + @QuotedColumn + N')' + N' AS [DistinctValueCount]' + CHAR(13) + CHAR(10) +
			N'FROM' + CHAR(13) + CHAR(10) + 
			CHAR(9) + @QuotedName + N';'

		EXEC [sys].[sp_executesql] @SqlCommand;
	END;
END;
GO



-- =============================================
-- MS_Description for procedure and its parameters: dbo.uspGetDistinctValueCount
-- =============================================

-- Description for procedure
EXEC [sys].[sp_addextendedproperty]
     @name = N'MS_Description',
     @value = N'Returns the number of distinct, non-NULL values in a specified column of a table or view.',
     @level0type = N'SCHEMA', @level0name = N'dbo',
     @level1type = N'PROCEDURE', @level1name = N'uspGetDistinctValueCount';
GO

-- Description for parameter: @SchemaName
EXEC [sys].[sp_addextendedproperty]
     @name = N'MS_Description',
     @value = N'The name of the schema containing the table or view.',
     @level0type = N'SCHEMA', @level0name = N'dbo',
     @level1type = N'PROCEDURE', @level1name = N'uspGetDistinctValueCount',
     @level2type = N'PARAMETER', @level2name = N'@SchemaName';
GO

-- Description for parameter: @Name
EXEC [sys].[sp_addextendedproperty]
     @name = N'MS_Description',
     @value = N'The name of the table or view.',
     @level0type = N'SCHEMA', @level0name = N'dbo',
     @level1type = N'PROCEDURE', @level1name = N'uspGetDistinctValueCount',
     @level2type = N'PARAMETER', @level2name = N'@Name';
GO

-- Description for parameter: @ColumnName
EXEC [sys].[sp_addextendedproperty]
     @name = N'MS_Description',
     @value = N'The name of the column whose distinct values are counted.',
     @level0type = N'SCHEMA', @level0name = N'dbo',
     @level1type = N'PROCEDURE', @level1name = N'uspGetDistinctValueCount',
     @level2type = N'PARAMETER', @level2name = N'@ColumnName';
GO