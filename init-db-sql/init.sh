#!/bin/bash

# Wait for SQL Server to be ready
echo "Waiting for SQL Server to start..."
sleep 30

# Test connection
echo "Testing SQL Server connection..."
until /opt/mssql-tools18/bin/sqlcmd -S localhost -U sa -P $SA_PASSWORD -C -Q "SELECT 1" > /dev/null 2>&1
do
    echo "SQL Server is not ready yet. Waiting..."
    sleep 5
done

echo "SQL Server is ready!"

# Run the initialization scripts
echo "Running ContosoRetail database initialization..."

# Run the local Contoso database creation script
/opt/mssql-tools18/bin/sqlcmd -S localhost -U sa -P $SA_PASSWORD -C -i /docker-entrypoint-initdb.d/00-create-contoso-local.sql

if [ $? -eq 0 ]; then
    echo "ContosoRetail database initialization completed successfully!"
else
    echo "Error: ContosoRetail database initialization failed!"
    exit 1
fi

# Enable Always On Availability Groups
echo "Configuring Always On Availability Groups..."
/opt/mssql-tools18/bin/sqlcmd -S localhost -U sa -P $SA_PASSWORD -C -i /docker-entrypoint-initdb.d/01-setup-always-on.sql

if [ $? -eq 0 ]; then
    echo "Always On Availability Groups configuration completed!"
else
    echo "Warning: Always On Availability Groups configuration may have failed"
fi

echo "Source database setup completed!"
