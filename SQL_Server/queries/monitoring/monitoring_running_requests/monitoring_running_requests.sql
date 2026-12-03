/*
	==================== Description ====================
	Provides information about currently executing SQL Server 
	requests, including session details, request status, 
	SQL batch and statement text, target database, execution 
	duration, CPU time, returned rows, read and write operations, 
	blocking sessions, and wait statistics. Results are ordered 
	by request start time in ascending order.
*/

SELECT
	[dmer].[session_id] AS [SessionId],
	[dmes].[login_time] AS [SessionLoginTime],
	[dmes].[login_name] AS [SessionLoginName],
	[dmes].[is_user_process] AS [SessionIsUserProcess],
	[dmes].[program_name] AS [SessionProgramName],
	DB_NAME([dmer].[database_id]) AS [RequestAgainstDatabase],
	[dmer].[start_time] AS [RequestStartTime],
	[dmer].[status] AS [RequestStatus],
	[dmer].[command] AS [RequestCommand],
	[dmest].[text] AS [RequestBatchText],
	SUBSTRING(
		[dmest].[text],
		([dmer].[statement_start_offset] / 2) + 1,
		(
			( 
				CASE WHEN [dmer].[statement_end_offset] = -1 
					THEN DATALENGTH([dmest].[text])
				ELSE
					[dmer].[statement_end_offset]
				END - [dmer].[statement_start_offset]
			) / 2 
		) + 1
	) AS [RequestStatementText],
	OBJECT_NAME([dmest].[objectid], [dmest].[dbid]) AS [RequestObjectName],
	[dmer].[total_elapsed_time] AS [RequestTotalElapsedTimeMs],
	CAST([dmer].[total_elapsed_time] / (1000.0 * 60) AS decimal(18, 2)) AS [RequestTotalElapsedTimeMinutes],
	CAST([dmer].[total_elapsed_time] / (1000.0 * 60 * 60) AS decimal(18, 2)) AS [RequestTotalElapsedTimeHours],
	[dmer].[cpu_time] AS [RequestCPUTimeMs],
	CAST([dmer].[cpu_time] / (1000.0 * 60) AS decimal(18, 2)) AS [RequestCPUTimeMinutes],
	CAST([dmer].[cpu_time] / (1000.0 * 60 * 60) AS decimal(18, 2)) AS [RequestCPUTimeHours],
	[dmer].[row_count] AS [RequestReturnedRows],
	[dmer].[reads] AS [RequestReads],
	[dmer].[writes] AS [RequestWrites],
	[dmer].[logical_reads] AS [RequestLogicalReads],
	[dmer].[blocking_session_id] AS [RequestBlockedBySession],
	[dmer].[wait_type] AS [RequestWaitType],
	[dmer].[wait_time] AS [RequestWaitTimeMs],
	CAST([dmer].[wait_time] / (1000.0 * 60) AS decimal(18, 2)) AS [RequestWaitTimeMinutes],
	CAST([dmer].[wait_time] / (1000.0 * 60 * 60) AS decimal(18, 2)) AS [RequestWaitTimeHours]
FROM
	[sys].[dm_exec_requests] [dmer]
LEFT JOIN
	[sys].[dm_exec_sessions] [dmes] ON [dmer].[session_id] = [dmes].[session_id]
CROSS APPLY 
	[sys].[dm_exec_sql_text]([dmer].[sql_handle]) [dmest]
ORDER BY
	[dmer].[start_time] ASC;