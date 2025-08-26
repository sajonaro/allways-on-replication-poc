-- Configure the replica server for Always On Availability Groups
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

-- Create certificate for Always On (same name as source for compatibility)
IF NOT EXISTS (SELECT * FROM sys.certificates WHERE name = 'ContosoRetail_Cert')
BEGIN
    CREATE CERTIFICATE ContosoRetail_Cert
    WITH SUBJECT = 'ContosoRetail Always On Certificate Replica';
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

PRINT 'Replica server configuration completed!';
GO
