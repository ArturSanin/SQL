USE [DatabaseName];
GO

SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

-- =============================================
-- Author:		Artur Sanin
-- Create date: 2026-12-24
-- Description: Drops all user-defined stored 
--				procedures in the current database, 
--				except for this procedure itself. 
--				The procedure must retain its schema 
--				(dbo) and name (uspDropAllUserProcedures), 
--				as these are used to exclude it from the 
--				DROP statements. Changing either the schema 
--				or the procedure name will cause the procedure 
--				to delete itself.
-- =============================================
CREATE OR ALTER PROCEDURE [dbo].[uspDropAllUserProcedures]
AS
BEGIN	
	SET NOCOUNT ON;

    DECLARE @SqlCommand nvarchar(max);

    SELECT
		@SqlCommand =
		STRING_AGG(
			N'DROP PROCEDURE ' + QUOTENAME(OBJECT_SCHEMA_NAME([p].[object_id])) + N'.' + QUOTENAME(OBJECT_NAME([p].[object_id])) + N';',
			CHAR(13) + CHAR(10) + 
			CHAR(13) + CHAR(10)
		)
	FROM
		[sys].[procedures] [p]
	WHERE
		[is_ms_shipped] = 0
	AND
		[p].[object_id] <> OBJECT_ID('dbo.uspDropAllUserProcedures');


	EXEC [sys].[sp_executesql] @SqlCommand
END;
GO



-- =============================================
-- MS_Description for procedure and its parameters: 
-- dbo.uspDropAllUserProcedures
-- =============================================

-- Description for procedure
EXEC [sys].[sp_addextendedproperty]
     @name = N'MS_Description',
     @value = N'Drops all user-defined stored procedures in the current database, except for this procedure itself. The procedure must retain its schema (dbo) and name (uspDropAllUserProcedures), as these are used to exclude it from the DROP statements. Changing either the schema or the procedure name will cause the procedure to delete itself.',
     @level0type = N'SCHEMA', @level0name = N'dbo',
     @level1type = N'PROCEDURE', @level1name = N'uspDropAllUserProcedures';
GO