USE [DatabaseName];
GO

SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
-- =============================================
-- Author:		Artur Sanin
-- Create date: 2026-12-05
-- Description: Procedure that runs for the specified number of hours.
--				Use for testing purposes only. The procedure continuously 
--				queries the DMV sys.dm_exec_requests and may cause high CPU utilization. 
--				Do not run unattended!
-- =============================================
CREATE OR ALTER PROCEDURE [dbo].[uspLongRunningProcedure]
(
	@Hours int
)
AS
BEGIN	
	SET NOCOUNT ON;

	IF @Hours IS NULL OR @Hours <= 0 BEGIN
		;THROW 51000, N'Parameter @Hours must be greater than zero.', 1
	END
	ELSE BEGIN
		DECLARE 
			@TotalElapsedTime bigint,
			@Milliseconds bigint = 60 * 60 * 1000 * CAST(@Hours AS bigint);

		-- Infinite loop.
		WHILE 1 = 1 BEGIN
			-- Retrieving the total elapsed time for the request executing the procedure.
			SELECT
				@TotalElapsedTime = [dmer].[total_elapsed_time]
			FROM
				[sys].[dm_exec_requests] [dmer]
			WHERE
				-- Session ID of the session executing the procedure.
				[dmer].[session_id] = @@SPID

			--	Ending execution after @Hours hours.
			IF @TotalElapsedTime >= @Milliseconds BEGIN
				BREAK
			END;
		END
	END
END;
GO



-- =============================================
-- MS_Description for procedure: dbo.uspLongRunningProcedure
-- =============================================

-- Description for procedure
EXEC [sys].[sp_addextendedproperty]
@name = N'MS_Description',
@value = N'Procedure that runs for the specified number of hours. Use for testing purposes only. The procedure continuously queries the DMV sys.dm_exec_requests and may cause high CPU utilization. Do not run unattended!',
@level0type = N'SCHEMA', @level0name = N'dbo',
@level1type = N'PROCEDURE', @level1name = N'uspLongRunningProcedure';
GO

-- Description for parameter: @Hours
EXEC [sys].[sp_addextendedproperty]
@name = N'MS_Description',
@value = N'The number of hours the procedure should run.',
@level0type = N'SCHEMA', @level0name = N'dbo',
@level1type = N'PROCEDURE', @level1name = N'uspLongRunningProcedure',
@level2type = N'PARAMETER', @level2name = N'@Hours';
GO