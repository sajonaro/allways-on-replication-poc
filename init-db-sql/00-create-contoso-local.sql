-- Create the Contoso database
USE master;
GO

IF NOT EXISTS (SELECT name FROM sys.databases WHERE name = 'ContosoRetail')
BEGIN
    CREATE DATABASE ContosoRetail;
END
GO

USE ContosoRetail;
GO

-- Enable Always On Availability Groups
ALTER DATABASE ContosoRetail SET RECOVERY FULL;
GO

-- Create sample tables
-- Customers table
IF NOT EXISTS (SELECT * FROM sysobjects WHERE name='Customers' AND xtype='U')
BEGIN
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
END
GO

-- Products table
IF NOT EXISTS (SELECT * FROM sysobjects WHERE name='Products' AND xtype='U')
BEGIN
    CREATE TABLE Products (
        ProductID INT IDENTITY(1,1) PRIMARY KEY,
        ProductName NVARCHAR(100) NOT NULL,
        Category NVARCHAR(50),
        Price DECIMAL(10,2) NOT NULL,
        StockQuantity INT DEFAULT 0,
        Description NVARCHAR(500),
        CreatedDate DATETIME2 DEFAULT GETDATE()
    );
END
GO

-- Orders table
IF NOT EXISTS (SELECT * FROM sysobjects WHERE name='Orders' AND xtype='U')
BEGIN
    CREATE TABLE Orders (
        OrderID INT IDENTITY(1,1) PRIMARY KEY,
        CustomerID INT NOT NULL,
        OrderDate DATETIME2 DEFAULT GETDATE(),
        TotalAmount DECIMAL(10,2) NOT NULL,
        Status NVARCHAR(20) DEFAULT 'Pending',
        FOREIGN KEY (CustomerID) REFERENCES Customers(CustomerID)
    );
END
GO

-- OrderItems table
IF NOT EXISTS (SELECT * FROM sysobjects WHERE name='OrderItems' AND xtype='U')
BEGIN
    CREATE TABLE OrderItems (
        OrderItemID INT IDENTITY(1,1) PRIMARY KEY,
        OrderID INT NOT NULL,
        ProductID INT NOT NULL,
        Quantity INT NOT NULL,
        UnitPrice DECIMAL(10,2) NOT NULL,
        FOREIGN KEY (OrderID) REFERENCES Orders(OrderID),
        FOREIGN KEY (ProductID) REFERENCES Products(ProductID)
    );
END
GO

-- Insert sample data into Customers (50 records)
INSERT INTO Customers (FirstName, LastName, Email, Phone, Address, City, State, ZipCode)
VALUES 
    ('John', 'Smith', 'john.smith@email.com', '555-0101', '123 Main St', 'New York', 'NY', '10001'),
    ('Jane', 'Doe', 'jane.doe@email.com', '555-0102', '456 Oak Ave', 'Los Angeles', 'CA', '90210'),
    ('Mike', 'Johnson', 'mike.johnson@email.com', '555-0103', '789 Pine Rd', 'Chicago', 'IL', '60601'),
    ('Sarah', 'Williams', 'sarah.williams@email.com', '555-0104', '321 Elm St', 'Houston', 'TX', '77001'),
    ('David', 'Brown', 'david.brown@email.com', '555-0105', '654 Maple Dr', 'Phoenix', 'AZ', '85001'),
    ('Lisa', 'Davis', 'lisa.davis@email.com', '555-0106', '987 Cedar Ln', 'Philadelphia', 'PA', '19101'),
    ('Robert', 'Miller', 'robert.miller@email.com', '555-0107', '147 Birch Way', 'San Antonio', 'TX', '78201'),
    ('Emily', 'Wilson', 'emily.wilson@email.com', '555-0108', '258 Spruce St', 'San Diego', 'CA', '92101'),
    ('James', 'Moore', 'james.moore@email.com', '555-0109', '369 Willow Ave', 'Dallas', 'TX', '75201'),
    ('Jessica', 'Taylor', 'jessica.taylor@email.com', '555-0110', '741 Poplar Rd', 'San Jose', 'CA', '95101'),
    ('Christopher', 'Anderson', 'chris.anderson@email.com', '555-0111', '852 Hickory Dr', 'Austin', 'TX', '73301'),
    ('Amanda', 'Thomas', 'amanda.thomas@email.com', '555-0112', '963 Walnut St', 'Jacksonville', 'FL', '32099'),
    ('Matthew', 'Jackson', 'matthew.jackson@email.com', '555-0113', '159 Chestnut Ave', 'Fort Worth', 'TX', '76101'),
    ('Ashley', 'White', 'ashley.white@email.com', '555-0114', '357 Sycamore Ln', 'Columbus', 'OH', '43085'),
    ('Joshua', 'Harris', 'joshua.harris@email.com', '555-0115', '468 Dogwood Way', 'Charlotte', 'NC', '28201'),
    ('Stephanie', 'Martin', 'stephanie.martin@email.com', '555-0116', '579 Redwood St', 'San Francisco', 'CA', '94101'),
    ('Daniel', 'Thompson', 'daniel.thompson@email.com', '555-0117', '681 Sequoia Ave', 'Indianapolis', 'IN', '46201'),
    ('Nicole', 'Garcia', 'nicole.garcia@email.com', '555-0118', '792 Magnolia Rd', 'Seattle', 'WA', '98101'),
    ('Ryan', 'Martinez', 'ryan.martinez@email.com', '555-0119', '813 Azalea Dr', 'Denver', 'CO', '80201'),
    ('Michelle', 'Robinson', 'michelle.robinson@email.com', '555-0120', '924 Jasmine St', 'Washington', 'DC', '20001'),
    ('Kevin', 'Clark', 'kevin.clark@email.com', '555-0121', '135 Rose Ave', 'Boston', 'MA', '02101'),
    ('Lauren', 'Rodriguez', 'lauren.rodriguez@email.com', '555-0122', '246 Lily Ln', 'El Paso', 'TX', '79901'),
    ('Brandon', 'Lewis', 'brandon.lewis@email.com', '555-0123', '357 Tulip Way', 'Detroit', 'MI', '48201'),
    ('Megan', 'Lee', 'megan.lee@email.com', '555-0124', '468 Daisy St', 'Nashville', 'TN', '37201'),
    ('Tyler', 'Walker', 'tyler.walker@email.com', '555-0125', '579 Violet Ave', 'Portland', 'OR', '97201'),
    ('Rachel', 'Hall', 'rachel.hall@email.com', '555-0126', '681 Iris Rd', 'Oklahoma City', 'OK', '73101'),
    ('Justin', 'Allen', 'justin.allen@email.com', '555-0127', '792 Orchid Dr', 'Las Vegas', 'NV', '89101'),
    ('Samantha', 'Young', 'samantha.young@email.com', '555-0128', '813 Peony St', 'Louisville', 'KY', '40201'),
    ('Jonathan', 'Hernandez', 'jonathan.hernandez@email.com', '555-0129', '924 Carnation Ave', 'Baltimore', 'MD', '21201'),
    ('Brittany', 'King', 'brittany.king@email.com', '555-0130', '135 Sunflower Ln', 'Milwaukee', 'WI', '53201'),
    ('Andrew', 'Wright', 'andrew.wright@email.com', '555-0131', '246 Marigold Way', 'Albuquerque', 'NM', '87101'),
    ('Kayla', 'Lopez', 'kayla.lopez@email.com', '555-0132', '357 Zinnia St', 'Tucson', 'AZ', '85701'),
    ('Nicholas', 'Hill', 'nicholas.hill@email.com', '555-0133', '468 Begonia Ave', 'Fresno', 'CA', '93701'),
    ('Alexis', 'Scott', 'alexis.scott@email.com', '555-0134', '579 Petunia Rd', 'Sacramento', 'CA', '94201'),
    ('Zachary', 'Green', 'zachary.green@email.com', '555-0135', '681 Geranium Dr', 'Long Beach', 'CA', '90801'),
    ('Hannah', 'Adams', 'hannah.adams@email.com', '555-0136', '792 Pansy St', 'Kansas City', 'MO', '64101'),
    ('Jacob', 'Baker', 'jacob.baker@email.com', '555-0137', '813 Snapdragon Ave', 'Mesa', 'AZ', '85201'),
    ('Courtney', 'Gonzalez', 'courtney.gonzalez@email.com', '555-0138', '924 Lavender Ln', 'Virginia Beach', 'VA', '23451'),
    ('Aaron', 'Nelson', 'aaron.nelson@email.com', '555-0139', '135 Sage Way', 'Atlanta', 'GA', '30301'),
    ('Danielle', 'Carter', 'danielle.carter@email.com', '555-0140', '246 Thyme St', 'Colorado Springs', 'CO', '80901'),
    ('Nathan', 'Mitchell', 'nathan.mitchell@email.com', '555-0141', '357 Basil Ave', 'Raleigh', 'NC', '27601'),
    ('Kimberly', 'Perez', 'kimberly.perez@email.com', '555-0142', '468 Mint Rd', 'Omaha', 'NE', '68101'),
    ('Jordan', 'Roberts', 'jordan.roberts@email.com', '555-0143', '579 Oregano Dr', 'Miami', 'FL', '33101'),
    ('Melissa', 'Turner', 'melissa.turner@email.com', '555-0144', '681 Rosemary St', 'Oakland', 'CA', '94601'),
    ('Adam', 'Phillips', 'adam.phillips@email.com', '555-0145', '792 Parsley Ave', 'Minneapolis', 'MN', '55401'),
    ('Crystal', 'Campbell', 'crystal.campbell@email.com', '555-0146', '813 Cilantro Ln', 'Tulsa', 'OK', '74101'),
    ('Eric', 'Parker', 'eric.parker@email.com', '555-0147', '924 Dill Way', 'Cleveland', 'OH', '44101'),
    ('Amber', 'Evans', 'amber.evans@email.com', '555-0148', '135 Fennel St', 'Wichita', 'KS', '67201'),
    ('Sean', 'Edwards', 'sean.edwards@email.com', '555-0149', '246 Chive Ave', 'Arlington', 'TX', '76001'),
    ('Tiffany', 'Collins', 'tiffany.collins@email.com', '555-0150', '357 Tarragon Rd', 'New Orleans', 'LA', '70112');
GO

-- Insert sample data into Products (30 records)
INSERT INTO Products (ProductName, Category, Price, StockQuantity, Description)
VALUES 
    ('Laptop Computer', 'Electronics', 899.99, 25, 'High-performance laptop with 16GB RAM'),
    ('Wireless Mouse', 'Electronics', 29.99, 100, 'Ergonomic wireless mouse with USB receiver'),
    ('Office Chair', 'Furniture', 199.99, 15, 'Comfortable ergonomic office chair'),
    ('Coffee Maker', 'Appliances', 79.99, 30, 'Programmable coffee maker with timer'),
    ('Smartphone', 'Electronics', 699.99, 20, 'Latest smartphone with advanced camera'),
    ('Desk Lamp', 'Furniture', 39.99, 50, 'LED desk lamp with adjustable brightness'),
    ('Bluetooth Speaker', 'Electronics', 49.99, 40, 'Portable Bluetooth speaker with bass boost'),
    ('Standing Desk', 'Furniture', 299.99, 10, 'Height-adjustable standing desk'),
    ('Tablet', 'Electronics', 399.99, 18, '10-inch tablet with high-resolution display'),
    ('Microwave Oven', 'Appliances', 129.99, 12, 'Compact microwave with digital controls'),
    ('Wireless Headphones', 'Electronics', 149.99, 35, 'Noise-canceling wireless headphones'),
    ('Bookshelf', 'Furniture', 89.99, 22, '5-shelf wooden bookshelf'),
    ('Blender', 'Appliances', 59.99, 28, 'High-speed blender for smoothies'),
    ('Monitor', 'Electronics', 249.99, 16, '24-inch 4K monitor with USB-C'),
    ('Dining Table', 'Furniture', 399.99, 8, 'Solid wood dining table for 6 people'),
    ('Air Fryer', 'Appliances', 89.99, 24, 'Digital air fryer with multiple presets'),
    ('Keyboard', 'Electronics', 79.99, 45, 'Mechanical keyboard with RGB lighting'),
    ('Sofa', 'Furniture', 799.99, 5, '3-seater leather sofa'),
    ('Vacuum Cleaner', 'Appliances', 179.99, 14, 'Bagless vacuum with HEPA filter'),
    ('Webcam', 'Electronics', 69.99, 32, '1080p webcam with auto-focus'),
    ('Bed Frame', 'Furniture', 299.99, 12, 'Queen size metal bed frame'),
    ('Toaster', 'Appliances', 39.99, 26, '4-slice toaster with browning control'),
    ('External Hard Drive', 'Electronics', 99.99, 38, '2TB external hard drive USB 3.0'),
    ('Nightstand', 'Furniture', 79.99, 20, 'Wooden nightstand with drawer'),
    ('Rice Cooker', 'Appliances', 49.99, 22, 'Automatic rice cooker with steamer'),
    ('Printer', 'Electronics', 129.99, 18, 'All-in-one wireless printer'),
    ('Wardrobe', 'Furniture', 499.99, 6, 'Large wardrobe with mirror doors'),
    ('Food Processor', 'Appliances', 119.99, 16, 'Multi-function food processor'),
    ('Router', 'Electronics', 89.99, 28, 'Dual-band wireless router'),
    ('Coffee Table', 'Furniture', 149.99, 14, 'Glass-top coffee table with storage');
GO

-- Insert sample data into Orders (80 records)
DECLARE @i INT = 1;
DECLARE @CustomerID INT;
DECLARE @TotalAmount DECIMAL(10,2);
DECLARE @OrderDate DATETIME2;

WHILE @i <= 80
BEGIN
    SET @CustomerID = (@i % 50) + 1; -- Cycle through customers 1-50
    SET @TotalAmount = ROUND(RAND() * 1000 + 50, 2); -- Random amount between 50-1050
    SET @OrderDate = DATEADD(DAY, -RAND() * 365, GETDATE()); -- Random date within last year
    
    INSERT INTO Orders (CustomerID, OrderDate, TotalAmount, Status)
    VALUES (@CustomerID, @OrderDate, @TotalAmount, 
            CASE 
                WHEN @i % 5 = 0 THEN 'Shipped'
                WHEN @i % 7 = 0 THEN 'Delivered'
                WHEN @i % 11 = 0 THEN 'Cancelled'
                ELSE 'Pending'
            END);
    
    SET @i = @i + 1;
END
GO

-- Insert sample data into OrderItems (100 records)
DECLARE @j INT = 1;
DECLARE @OrderID INT;
DECLARE @ProductID INT;
DECLARE @Quantity INT;
DECLARE @UnitPrice DECIMAL(10,2);

WHILE @j <= 100
BEGIN
    SET @OrderID = (@j % 80) + 1; -- Cycle through orders 1-80
    SET @ProductID = (@j % 30) + 1; -- Cycle through products 1-30
    SET @Quantity = (RAND() * 5) + 1; -- Random quantity 1-6
    
    -- Get the actual product price
    SELECT @UnitPrice = Price FROM Products WHERE ProductID = @ProductID;
    
    INSERT INTO OrderItems (OrderID, ProductID, Quantity, UnitPrice)
    VALUES (@OrderID, @ProductID, @Quantity, @UnitPrice);
    
    SET @j = @j + 1;
END
GO

-- Create indexes for better performance
CREATE INDEX IX_Orders_CustomerID ON Orders(CustomerID);
CREATE INDEX IX_OrderItems_OrderID ON OrderItems(OrderID);
CREATE INDEX IX_OrderItems_ProductID ON OrderItems(ProductID);
CREATE INDEX IX_Products_Category ON Products(Category);
GO

PRINT 'Database ContosoRetail created successfully with sample data!';
PRINT 'Tables created: Customers (50 records), Products (30 records), Orders (80 records), OrderItems (100 records)';
GO
