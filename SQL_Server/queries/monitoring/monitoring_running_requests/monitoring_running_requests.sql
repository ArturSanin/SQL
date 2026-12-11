/*
	==================== Description ====================
	Provides information about currently executing SQL Server
	requests, including session and connection details, SQL
	batch and statement text, execution statistics, memory
	grants, blocking, and wait information.
*/

WITH [cteConnections] AS (
	SELECT
		[connection_id] AS [ConnectionId],
		JSON_OBJECT(
			N'ConnectTime': [dmec].[connect_time],
			N'NetTransport': [net_transport],
			N'ProtocolType': [protocol_type],
			N'ProtocolVersion': [protocol_version],
			N'EndpointId': [endpoint_id],
			N'Endpoint': JSON_QUERY(
				(
					SELECT 
						[e].[name] AS [Name],
						[e].[protocol_desc] AS [Protocol],
						[e].[type_desc] AS [Type],
						[e].[state_desc] AS [State],
						[e].[is_admin_endpoint] AS [IsAdminEndpoint]
					FROM
						[sys].[endpoints] [e]
					WHERE
						[e].[endpoint_id] = [dmec].[endpoint_id]
					FOR JSON PATH, INCLUDE_NULL_VALUES
				)
			),
			N'EncryptOption': [encrypt_option],
			N'AuthScheme': [auth_scheme],
			N'NodeAffinity': [node_affinity],
			N'NumReads': [num_reads],
			N'NumWrites': [num_writes],
			N'LastRead': [last_read],
			N'LastWrite': [last_write],
			N'NetPacketSize': [net_packet_size],
			N'ClientNetAddress': [client_net_address],
			N'ClientTcpPort': [client_tcp_port],
			N'LocalNetAddress': [local_net_address],
			N'LocalTcpPort': [local_tcp_port],
			N'ParentConnectionId': [parent_connection_id]
		) AS [ConnectionJSON]
	FROM
		[sys].[dm_exec_connections] [dmec]
)

SELECT
	[dmer].[session_id] AS [SessionId],
	[dmer].request_id AS [RequestId],
	[dmes].[login_time] AS [SessionLoginTime],
	[dmes].[login_name] AS [SessionLoginName],
	[dmes].[is_user_process] AS [SessionIsUserProcess],
	[dmes].[program_name] AS [SessionProgramName],
	DB_NAME([dmer].[database_id]) AS [RequestAgainstDatabase],
	[dmer].[connection_id] AS [RequestConnectionId],
	[cteC].[ConnectionJSON] AS [RequestConnectionJSON],
	[m].[text] AS [LastErrorText],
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
	) AS [RequestCurrentExecutedStatementText],
	[dmeqp].[query_plan] AS [RequestBatchExecutionPlan],
	[dmer].[total_elapsed_time] AS [RequestTotalElapsedTimeMilliseconds],
	[dmer].[total_elapsed_time] / 1000 AS [RequestTotalElapsedTimeSeconds],
	[dmer].[total_elapsed_time] / (60 * 1000) AS [RequestTotalElapsedTimeMinutes],
	[dmer].[total_elapsed_time] / (60 * 60 * 1000) AS [RequestTotalElapsedTimeHours],
	[dmer].[cpu_time] AS [RequestCPUTimeMilliseconds],
	[dmer].[cpu_time] / 1000 AS [RequestCPUTimeSeconds],
	[dmer].[cpu_time] / (60 * 1000) AS [RequestCPUTimeMinutes],
	[dmer].[cpu_time] / (60 * 60 * 1000) AS [RequestCPUTimeHours],
	[dmer].[row_count] AS [RequestReturnedRows],
	[dmer].[reads] AS [RequestReads],
	[dmer].[writes] AS [RequestWrites],
	[dmer].[logical_reads] AS [RequestLogicalReads],
	/* Blocked requests */
	[dmer].[blocking_session_id] AS [RequestBlockedBySession],
	[dmer].[wait_type] AS [RequestWaitType],
	[dmer].[last_wait_type] AS [RequestLastWaitType],
	[dmer].[wait_time] AS [RequestWaitTimeMilliseconds],
	[dmer].[wait_time] / 1000 AS [RequestWaitTimeSeconds],
	[dmer].[wait_time] / (60 * 1000) AS [RequestWaitTimeMinutes],
	[dmer].[wait_time] / (60 * 60 * 1000) AS [RequestWaitTimeHours],
	/* Request object metadata */
	OBJECT_SCHEMA_NAME([dmest].[objectid], [dmest].[dbid]) AS [RequestObjectSchema],
	OBJECT_NAME([dmest].[objectid], [dmest].[dbid]) AS [RequestObjectName],
	OBJECT_DEFINITION([dmest].[objectid]) AS [RequestObjectDefinition], -- Resolved in the current database context.
	/* Request memory grant statistics */
	[dmeqmg].[request_time] AS [MemoryRequestTime],
	[dmeqmg].[grant_time] AS [MemoryGrantTime],
	[dmeqmg].[requested_memory_kb] AS [RequestedMemoryKB],
	CAST([dmeqmg].[requested_memory_kb] / 1024.0 AS decimal(18, 2)) AS [RequestedMemoryMB],
	CAST([dmeqmg].[requested_memory_kb] / (1024.0 * 1024.0) AS decimal(18, 2)) AS [RequestedMemoryGB],
    [dmeqmg].[granted_memory_kb] AS [GrantedMemoryKB],
    CAST([dmeqmg].[granted_memory_kb] / 1024.0 AS decimal(18, 2)) AS [GrantedMemoryMB],
    CAST([dmeqmg].[granted_memory_kb] / (1024.0 * 1024.0) AS decimal(18, 2)) AS [GrantedMemoryGB],
	[dmeqmg].[required_memory_kb] AS [RequiredMemoryKB], 
	CAST([dmeqmg].[required_memory_kb] / 1024.0 AS decimal(18, 2)) AS [RequiredMemoryMB],
	CAST([dmeqmg].[required_memory_kb] / (1024.0 * 1024.0) AS decimal(18, 2)) AS [RequiredMemoryGB],
	[dmeqmg].[used_memory_kb] AS [UsedMemoryKB],
	CAST([dmeqmg].[used_memory_kb] / 1024.0 AS decimal(18, 2)) AS [UsedMemoryMB],
	CAST([dmeqmg].[used_memory_kb] / (1024.0 * 1024.0) AS decimal(18, 2)) AS [UsedMemoryGB],
	[dmeqmg].[max_used_memory_kb] AS [MaxUsedMemoryKB],
	CAST([dmeqmg].[max_used_memory_kb] / 1024.0 AS decimal(18, 2)) AS [MaxUsedMemoryMB],
	CAST([dmeqmg].[max_used_memory_kb] / (1024.0 * 1024.0) AS decimal(18, 2)) AS [MaxUsedMemoryGB],
	[dmeqmg].[ideal_memory_kb] AS [IdealMemoryKB],
	CAST([dmeqmg].[ideal_memory_kb] / 1024.0 AS decimal(18, 2)) AS [IdealMemoryMB],
	CAST([dmeqmg].[ideal_memory_kb] / (1024.0 * 1024.0) AS decimal(18, 2)) AS [IdealMemoryGB],
	[dmeqmg].[wait_time_ms] AS [WaitTimeMilliseconds],
	[dmeqmg].[wait_time_ms] / 1000 AS [WaitTimeSeconds],
	[dmeqmg].[wait_time_ms] / (60 * 1000) AS [WaitTimeMinutes],
	[dmeqmg].[wait_time_ms] / (60 * 60 * 1000) AS [WaitTimeHours]
FROM
	[sys].[dm_exec_requests] [dmer]
LEFT JOIN
	[sys].[dm_exec_sessions] [dmes] ON [dmer].[session_id] = [dmes].[session_id]
LEFT JOIN
	[sys].[messages] [m] ON [dmes].[prev_error] = [m].[message_id] AND [m].[language_id] = 1033
OUTER APPLY 
	[sys].[dm_exec_sql_text]([dmer].[sql_handle]) [dmest]
OUTER APPLY
	[sys].[dm_exec_query_plan]([dmer].[plan_handle]) [dmeqp]
LEFT JOIN
	[cteConnections] [cteC] ON [dmer].[connection_id] = [cteC].[ConnectionId]
LEFT JOIN
	[sys].[dm_exec_query_memory_grants] [dmeqmg] ON [dmer].[session_id] = [dmeqmg].[session_id] AND [dmer].[request_id] = [dmeqmg].[request_id]
WHERE
	[dmer].[session_id] <> @@SPID
ORDER BY
	[dmes].[is_user_process] DESC,
	[dmer].[start_time] ASC;