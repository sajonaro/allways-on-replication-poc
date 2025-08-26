# MSSQL Always-On Replication POC

This project demonstrates a SQL Server Always On Availability Groups setup with a primary database (mssql-source) and a read-only replica (mssql-replica) using Docker containers.

## Architecture

- **mssql-source**: Primary SQL Server instance (port 1433)
  - Contains the ContosoRetail database with sample data
  - Configured as the primary replica in the availability group
  
- **mssql-replica**: Secondary SQL Server instance (port 1434)
  - Read-only replica of the ContosoRetail database
  - Configured for asynchronous commit mode

## Database Schema

The ContosoRetail database includes the following tables with sample data:

- **Customers**: 50 sample customer records
- **Products**: 30 sample product records  
- **Orders**: 80 sample order records
- **OrderItems**: 100 sample order item records

## Quick Start

1. **Start the containers:**
   ```bash
   docker-compose up -d
   ```

2. **Monitor the initialization:**
   ```bash
   # Watch source initialization
   docker logs -f mssql-source
   
   # Watch replica initialization  
   docker logs -f mssql-replica
   ```

3. **Wait for both containers to be healthy:**
   ```bash
   docker-compose ps
   ```

## Testing the Setup

### Connect to Primary (Read/Write)
```bash
# Using sqlcmd
docker exec -it mssql-source /opt/mssql-tools18/bin/sqlcmd -S localhost -U sa -P TempSA_Password123! -C

# Or from host machine
sqlcmd -S localhost,1433 -U sa -P TempSA_Password123! -C
```

### Connect to Replica (Read-Only)
```bash
# Using sqlcmd
docker exec -it mssql-replica /opt/mssql-tools18/bin/sqlcmd -S localhost -U sa -P TempSA_Password123! -C

# Or from host machine  
sqlcmd -S localhost,1434 -U sa -P TempSA_Password123! -C
```

### Test Queries

#### Verify Database Exists
```sql
USE ContosoRetail;
SELECT COUNT(*) as CustomerCount FROM Customers;
SELECT COUNT(*) as ProductCount FROM Products;
SELECT COUNT(*) as OrderCount FROM Orders;
SELECT COUNT(*) as OrderItemCount FROM OrderItems;
```

#### Check Availability Group Status
```sql
-- Run on primary
SELECT 
    ag.name AS AvailabilityGroupName,
    ar.replica_server_name AS ReplicaServerName,
    ar.role_desc AS Role,
    ar.availability_mode_desc AS AvailabilityMode,
    drs.synchronization_state_desc AS SyncState
FROM sys.availability_groups ag
INNER JOIN sys.availability_replicas ar ON ag.group_id = ar.group_id
LEFT JOIN sys.dm_hadr_database_replica_states drs ON ar.replica_id = drs.replica_id
ORDER BY ar.replica_server_name;
```

#### Test Replication
```sql
-- On primary (mssql-source), insert a new customer
USE ContosoRetail;
INSERT INTO Customers (FirstName, LastName, Email, Phone, Address, City, State, ZipCode)
VALUES ('Test', 'User', 'test.user@email.com', '555-9999', '123 Test St', 'Test City', 'TS', '12345');

-- Check the new record
SELECT TOP 5 * FROM Customers ORDER BY CustomerID DESC;
```

```sql
-- On replica (mssql-replica), verify the data replicated
USE ContosoRetail;
SELECT TOP 5 * FROM Customers ORDER BY CustomerID DESC;
```

## File Structure

```
init-db-sql/
├── init.sh                      # Source database initialization script
├── init-replica.sh              # Replica initialization script
├── 00-create-contoso-local.sql  # Creates database and sample data
├── 01-setup-always-on.sql       # Configures Always On on source
├── 02-setup-replica.sql         # Configures replica server
├── 03-restore-database.sql      # Creates database structure on replica
└── 04-setup-availability-group.sql # Sets up availability group
```

## Connection Details

| Component | Host | Port | Username | Password |
|-----------|------|------|----------|----------|
| Primary DB | localhost | 1433 | sa | TempSA_Password123! |
| Replica DB | localhost | 1434 | sa | TempSA_Password123! |

## Troubleshooting

### Check Container Status
```bash
docker-compose ps
docker logs mssql-source
docker logs mssql-replica
```

### Verify Network Connectivity
```bash
# Test if containers can reach each other
docker exec mssql-source ping mssql-replica
docker exec mssql-replica ping mssql-source
```

### Check Always On Status
```sql
-- Check if Always On is enabled
SELECT SERVERPROPERTY('IsHadrEnabled') AS IsAlwaysOnEnabled;

-- Check availability group status
SELECT * FROM sys.availability_groups;
SELECT * FROM sys.availability_replicas;
```

### Reset Environment
```bash
# Stop and remove containers
docker-compose down

# Remove volumes (WARNING: This will delete all data)
docker volume prune

# Start fresh
docker-compose up -d
```

## Production Considerations

This is a POC setup. For production use, consider:

1. **Security**: Use strong passwords and certificates
2. **Storage**: Use persistent volumes with proper backup strategies
3. **Networking**: Configure proper firewall rules and network security
4. **Monitoring**: Implement comprehensive monitoring and alerting
5. **Backup**: Set up automated backup procedures
6. **Performance**: Tune SQL Server settings for your workload
7. **High Availability**: Consider multiple replicas and automatic failover

## Notes

- The replica is configured for **asynchronous commit** mode for better performance
- The replica allows **read-only connections** for reporting workloads
- Always On Availability Groups require SQL Server Enterprise Edition (this POC uses Evaluation edition)
- The setup uses manual failover mode - automatic failover would require additional configuration


