-- Test script to verify the MSSQL replication setup
-- Run this on the PRIMARY (mssql-source) to test basic functionality

USE ContosoRetail;
GO

-- Verify database exists and has data
PRINT 'Testing ContosoRetail database on PRIMARY...';
SELECT 'Customers' as TableName, COUNT(*) as RecordCount FROM Customers
UNION ALL
SELECT 'Products', COUNT(*) FROM Products  
UNION ALL
SELECT 'Orders', COUNT(*) FROM Orders
UNION ALL
SELECT 'OrderItems', COUNT(*) FROM OrderItems;
GO

-- Test inserting a new record
PRINT 'Inserting test record...';
INSERT INTO Customers (FirstName, LastName, Email, Phone, Address, City, State, ZipCode)
VALUES ('Test', 'Replication', 'test.replication@email.com', '555-TEST', '123 Test Ave', 'Test City', 'TC', '12345');
GO

-- Verify the insert
PRINT 'Verifying test record...';
SELECT TOP 1 * FROM Customers WHERE Email = 'test.replication@email.com';
GO

-- Show some sample data
PRINT 'Sample customer data:';
SELECT TOP 5 CustomerID, FirstName, LastName, Email, City, State 
FROM Customers 
ORDER BY CustomerID DESC;
GO

PRINT 'Sample product data:';
SELECT TOP 5 ProductID, ProductName, Category, Price, StockQuantity 
FROM Products 
ORDER BY ProductID;
GO

PRINT 'Sample order data:';
SELECT TOP 5 o.OrderID, c.FirstName + ' ' + c.LastName as CustomerName, 
       o.OrderDate, o.TotalAmount, o.Status
FROM Orders o
INNER JOIN Customers c ON o.CustomerID = c.CustomerID
ORDER BY o.OrderDate DESC;
GO
