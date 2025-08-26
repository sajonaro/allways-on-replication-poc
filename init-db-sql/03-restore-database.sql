-- Restore the ContosoRetail database on the replica from the source backup
USE master;
GO

-- Copy backup files from source to replica (using network path)
-- Note: In a real environment, you would use shared storage or network backup location
-- For this POC, we'll use a simplified approach with log shipping

DECLARE @BackupPath NVARCHAR(500) = '\\mssql-source\backup\ContosoRetail_Full.bak';
DECLARE @LogBackupPath NVARCHAR(500) = '\\mssql-source\backup\ContosoRetail_Log.trn';

-- For Docker environment, we'll use a different approach
-- Copy the backup file from source container (this would be done via shared volume in production)

-- First, let's try to restore from a shared location or create the database manually
-- Since we can't easily share files between containers in this setup, 
-- we'll recreate the database structure and then set up log shipping

-- Check if database already exists
IF EXISTS (SELECT name FROM sys.databases WHERE name = 'ContosoRetail')
BEGIN
    DROP DATABASE ContosoRetail;
END
GO

-- Create the database on replica
CREATE DATABASE ContosoRetail;
GO

-- Set recovery model to FULL for Always On
ALTER DATABASE ContosoRetail SET RECOVERY FULL;
GO

-- Use the database
USE ContosoRetail;
GO

-- Create the same table structure as source
-- Customers table
CREATE TABLE Customers (
    CustomerID INT IDENTITY(1,1) PRIMARY KEY,
    FirstName NVARCHAR(50) NOT NULL,
    LastName NVARCHAR(50) NOT NULL,
    Email NVARCHAR(100) UNIQUE NOT NULL,
    Phone NVARCHAR(20),
    Address NVARCHAR(200),
    City NVARCHAR(50),
    State NVARCHAR(50),
    ZipCode NVARCHAR(10),
    CreatedDate DATETIME2 DEFAULT GETDATE()
);
GO

-- Products table
CREATE TABLE Products (
    ProductID INT IDENTITY(1,1) PRIMARY KEY,
    ProductName NVARCHAR(100) NOT NULL,
    Category NVARCHAR(50),
    Price DECIMAL(10,2) NOT NULL,
    StockQuantity INT DEFAULT 0,
    Description NVARCHAR(500),
    CreatedDate DATETIME2 DEFAULT GETDATE()
);
GO

-- Orders table
CREATE TABLE Orders (
    OrderID INT IDENTITY(1,1) PRIMARY KEY,
    CustomerID INT NOT NULL,
    OrderDate DATETIME2 DEFAULT GETDATE(),
    TotalAmount DECIMAL(10,2) NOT NULL,
    Status NVARCHAR(20) DEFAULT 'Pending',
    FOREIGN KEY (CustomerID) REFERENCES Customers(CustomerID)
);
GO

-- OrderItems table
CREATE TABLE OrderItems (
    OrderItemID INT IDENTITY(1,1) PRIMARY KEY,
    OrderID INT NOT NULL,
    ProductID INT NOT NULL,
    Quantity INT NOT NULL,
    UnitPrice DECIMAL(10,2) NOT NULL,
    FOREIGN KEY (OrderID) REFERENCES Orders(OrderID),
    FOREIGN KEY (ProductID) REFERENCES Products(ProductID)
);
GO

-- Create indexes for better performance
CREATE INDEX IX_Orders_CustomerID ON Orders(CustomerID);
CREATE INDEX IX_OrderItems_OrderID ON OrderItems(OrderID);
CREATE INDEX IX_OrderItems_ProductID ON OrderItems(ProductID);
CREATE INDEX IX_Products_Category ON Products(Category);
GO

-- Note: In a production environment, you would restore from actual backup files
-- For this POC, the replica will start empty and sync via Always On Availability Groups

PRINT 'Database structure created on replica!';
PRINT 'Ready for Always On Availability Group configuration.';
GO
