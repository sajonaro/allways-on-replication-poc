#!/bin/bash

# Wait for SQL Server to be ready
echo "Waiting for SQL Server replica to start..."
sleep 30

# Test connection
echo "Testing SQL Server replica connection..."
until /opt/mssql-tools18/bin/sqlcmd -S localhost -U sa -P $SA_PASSWORD -C -Q "SELECT 1" > /dev/null 2>&1
do
    echo "SQL Server replica is not ready yet. Waiting..."
    sleep 5
done

echo "SQL Server replica is ready!"

# Wait for source to be ready
echo "Waiting for source database to be ready..."
until /opt/mssql-tools18/bin/sqlcmd -S mssql-source -U sa -P $SA_PASSWORD -C -Q "SELECT 1" > /dev/null 2>&1
do
    echo "Source SQL Server is not ready yet. Waiting..."
    sleep 10
done

echo "Source SQL Server is ready!"

# Configure replica
echo "Configuring replica server..."
/opt/mssql-tools18/bin/sqlcmd -S localhost -U sa -P $SA_PASSWORD -C -i /docker-entrypoint-initdb.d/02-setup-replica.sql

if [ $? -eq 0 ]; then
    echo "Replica configuration completed successfully!"
else
    echo "Error: Replica configuration failed!"
    exit 1
fi

# Restore database from source
echo "Restoring database from source..."
/opt/mssql-tools18/bin/sqlcmd -S localhost -U sa -P $SA_PASSWORD -C -i /docker-entrypoint-initdb.d/03-restore-database.sql

if [ $? -eq 0 ]; then
    echo "Database restore completed successfully!"
else
    echo "Error: Database restore failed!"
    exit 1
fi

# Setup availability group
echo "Setting up availability group..."
/opt/mssql-tools18/bin/sqlcmd -S localhost -U sa -P $SA_PASSWORD -C -i /docker-entrypoint-initdb.d/04-setup-availability-group.sql

if [ $? -eq 0 ]; then
    echo "Availability group setup completed successfully!"
else
    echo "Warning: Availability group setup may have failed"
fi

echo "Replica setup completed!"
