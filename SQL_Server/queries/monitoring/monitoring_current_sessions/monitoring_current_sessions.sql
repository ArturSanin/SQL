/*
==================== Description ====================
Provides an overview of SQL Server sessions and their
currently executing requests, including execution
statistics, resource consumption, SQL statements,
blocking, and wait information. Results are ordered
by user process status, session login time, session ID,
and request ID in ascending order.
*/

SELECT
	[dmes].[session_id] AS [SessionId],
	DATEDIFF(MINUTE, [dmes].[login_time], GETDATE()) AS [SessionTimeMinutes],
	DB_NAME([dmes].[database_id]) AS [Database],
	[dmes].[status] AS [Status],
	[dmes].[is_user_process] AS [IsUserProcess],
	[dmes].[login_name] AS [LoginName],
	[dmes].[login_time] AS [LoginTime],
	[dmes].[host_name] AS [HostName],
	[dmes].[program_name] AS [ProgramName],
	[dmes].[client_interface_name] AS [ClientInterfaceName],
	[m].[text] AS [LastErrorText],
	[dmes].[last_request_start_time] AS [LastRequestStartTime],	
	[dmes].[last_request_end_time] AS [LastRequestEndTime],
	[dmes].[row_count] AS [LastRequestRowCount],
	[dmes].[cpu_time] AS [CPUTimeMilliseconds],
	[dmes].[cpu_time] / 1000 AS [CPUTimeSeconds],
	[dmes].[cpu_time] / (60 * 1000) AS [CPUTimeMinutes],
	[dmes].[cpu_time] / (60 * 60 * 1000) AS [CPUTimeHours],
	[dmes].[memory_usage] * 8 AS [MemoryUsageKB],
	CAST(([dmes].[memory_usage] * 8) / 1024.0 AS decimal(18, 4)) AS [MemoryUsageMB],
	CAST(([dmes].[memory_usage] * 8) / (1024.0 * 1024.0) AS decimal(18, 4)) AS [MemoryUsageGB],
	[dmes].[total_elapsed_time] AS [SessionTotalElapsedTimeMilliseconds],
	[dmes].[total_elapsed_time] / 1000 AS [SessionTotalElapsedTimeSeconds],
	[dmes].[total_elapsed_time] / (60 * 1000) AS [SessionTotalElapsedTimeMinutes],
	[dmes].[total_elapsed_time] / (60 * 60 * 1000) AS [SessionTotalElapsedTimeHours],
	[dmer].[request_id] AS [RequestId],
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
	[dmer].[total_elapsed_time] AS [CurrentRequestTotalElapsedTimeMilliseconds],
	[dmer].[total_elapsed_time] / 1000 AS [CurrentRequestTotalElapsedTimeSeconds],
	[dmer].[total_elapsed_time] / (60 * 1000) AS [CurrentRequestTotalElapsedTimeMinutes],
	[dmer].[total_elapsed_time] / (60 * 60 * 1000) AS [CurrentRequestTotalElapsedTimeHours],
	[dmer].[cpu_time] AS [CurrentRequestCPUTimeMilliseconds],
	[dmer].[cpu_time] / 1000 AS [CurrentRequestCPUTimeSeconds],
	[dmer].[cpu_time] / (60 * 1000) AS [CurrentRequestCPUTimeMinutes],
	[dmer].[cpu_time] / (60 * 60 * 1000) AS [CurrentRequestCPUTimeHours],
	[dmer].[reads] AS [RequestReads],
	[dmer].[writes] AS [RequestWrites],
	[dmer].[logical_reads] AS [RequestLogicalReads],
	[dmer].[blocking_session_id] AS [RequestBlockedBySession],
	[dmer].[wait_type] AS [RequestWaitType],
	[dmer].[wait_time] AS [RequestWaitTimeMilliseconds],
	[dmer].[wait_time] / 1000 AS [RequestWaitTimeSeconds],
	[dmer].[wait_time] / (60 * 1000) AS [RequestWaitTimeMinutes],
	[dmer].[wait_time] / (60 * 60 * 1000) AS [RequestWaitTimeHours],
	OBJECT_SCHEMA_NAME([dmest].[objectid], [dmest].[dbid]) AS [RequestObjectSchema],
	OBJECT_NAME([dmest].[objectid], [dmest].[dbid]) AS [RequestObjectName]
FROM
	[sys].[dm_exec_sessions] [dmes]
LEFT JOIN
	[sys].[dm_exec_requests] [dmer] ON [dmes].[session_id] = [dmer].[session_id]
OUTER APPLY
	[sys].[dm_exec_sql_text]([dmer].[sql_handle]) [dmest]
LEFT JOIN
	[sys].[messages] [m] ON [dmes].[prev_error] = [m].[message_id] AND [m].[language_id] = 1033
WHERE
	[dmes].[session_id] <> @@SPID
ORDER BY
	[dmes].[is_user_process] DESC,
	[dmes].[login_time] ASC,
	[dmes].[session_id] ASC,
	[dmer].[request_id] ASC;