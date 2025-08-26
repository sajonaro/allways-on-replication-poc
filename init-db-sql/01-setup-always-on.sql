-- Enable Always On Availability Groups on the source instance
USE master;
GO

-- Enable Always On Availability Groups
EXEC sp_configure 'show advanced options', 1;
RECONFIGURE;
GO

EXEC sp_configure 'contained database authentication', 1;
RECONFIGURE;
GO

-- Create database master key if it doesn't exist
IF NOT EXISTS (SELECT * FROM sys.symmetric_keys WHERE symmetric_key_id = 101)
BEGIN
    CREATE MASTER KEY ENCRYPTION BY PASSWORD = 'TempSA_Password123!';
END
GO

-- Create certificate for Always On
IF NOT EXISTS (SELECT * FROM sys.certificates WHERE name = 'ContosoRetail_Cert')
BEGIN
    CREATE CERTIFICATE ContosoRetail_Cert
    WITH SUBJECT = 'ContosoRetail Always On Certificate';
END
GO

-- Create endpoint for Always On
IF NOT EXISTS (SELECT * FROM sys.endpoints WHERE name = 'ContosoRetail_Endpoint')
BEGIN
    CREATE ENDPOINT ContosoRetail_Endpoint
    AS TCP (LISTENER_PORT = 5022, LISTENER_IP = ALL)
    FOR DATA_MIRRORING (
        ROLE = ALL,
        AUTHENTICATION = CERTIFICATE ContosoRetail_Cert,
        ENCRYPTION = REQUIRED ALGORITHM AES
    );
END
GO

-- Start the endpoint
ALTER ENDPOINT ContosoRetail_Endpoint STATE = STARTED;
GO

-- Backup the database for log shipping/replication
USE ContosoRetail;
GO

-- Take a full backup
BACKUP DATABASE ContosoRetail 
TO DISK = '/var/opt/mssql/data/ContosoRetail_Full.bak'
WITH FORMAT, INIT, COMPRESSION;
GO

-- Take a log backup
BACKUP LOG ContosoRetail 
TO DISK = '/var/opt/mssql/data/ContosoRetail_Log.trn'
WITH FORMAT, INIT, COMPRESSION;
GO

-- Create availability group (this will be used later when replica is ready)
USE master;
GO

-- Note: The availability group creation will be done after the replica is configured
-- This script prepares the source for replication

PRINT 'Always On Availability Groups setup completed on source!';
PRINT 'Database backups created for replica initialization.';
GO
