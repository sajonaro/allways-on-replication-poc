-- Setup Always On Availability Group
USE master;
GO

-- Create the availability group on the primary (source) server
-- This script will be executed on the replica, but it will connect to the primary to create the AG

DECLARE @sql NVARCHAR(MAX);

-- First, create the availability group on the primary server
SET @sql = N'
USE master;

-- Create availability group if it doesn''t exist
IF NOT EXISTS (SELECT * FROM sys.availability_groups WHERE name = ''ContosoRetailAG'')
BEGIN
    CREATE AVAILABILITY GROUP ContosoRetailAG
    WITH (
        AUTOMATED_BACKUP_PREFERENCE = SECONDARY,
        FAILURE_CONDITION_LEVEL = 3,
        HEALTH_CHECK_TIMEOUT = 30000
    )
    FOR DATABASE ContosoRetail
    REPLICA ON 
        N''mssql-source'' WITH (
            ENDPOINT_URL = N''TCP://mssql-source:5022'',
            AVAILABILITY_MODE = SYNCHRONOUS_COMMIT,
            FAILOVER_MODE = MANUAL,
            SECONDARY_ROLE(ALLOW_CONNECTIONS = READ_ONLY)
        ),
        N''mssql-replica'' WITH (
            ENDPOINT_URL = N''TCP://mssql-replica:5022'',
            AVAILABILITY_MODE = ASYNCHRONOUS_COMMIT,
            FAILOVER_MODE = MANUAL,
            SECONDARY_ROLE(ALLOW_CONNECTIONS = READ_ONLY)
        );
END
';

-- Execute on primary server
EXEC sp_executesql @sql;

-- Wait a moment for the AG to be created
WAITFOR DELAY '00:00:05';

-- Join this replica to the availability group
IF NOT EXISTS (SELECT * FROM sys.dm_hadr_availability_replica_states WHERE replica_server_name = @@SERVERNAME)
BEGIN
    ALTER AVAILABILITY GROUP ContosoRetailAG JOIN;
END
GO

-- Join the database to the availability group on this replica
IF NOT EXISTS (SELECT * FROM sys.dm_hadr_database_replica_states WHERE database_name = 'ContosoRetail' AND replica_server_name = @@SERVERNAME)
BEGIN
    ALTER DATABASE ContosoRetail SET HADR AVAILABILITY GROUP = ContosoRetailAG;
END
GO

-- Verify the setup
SELECT 
    ag.name AS AvailabilityGroupName,
    ar.replica_server_name AS ReplicaServerName,
    ar.role_desc AS Role,
    ar.availability_mode_desc AS AvailabilityMode,
    ar.failover_mode_desc AS FailoverMode,
    ar.secondary_role_allow_connections_desc AS SecondaryConnections
FROM sys.availability_groups ag
INNER JOIN sys.availability_replicas ar ON ag.group_id = ar.group_id
ORDER BY ar.replica_server_name;

PRINT 'Availability Group setup completed!';
PRINT 'ContosoRetail database is now configured for Always On replication.';
PRINT 'Primary: mssql-source (port 1433)';
PRINT 'Secondary: mssql-replica (port 1434) - READ ONLY';
GO
