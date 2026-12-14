/* ============================================================================
   MadMaxGaming - one-time local setup script for SQL Server Express / Developer
   Run in SQL Server Management Studio (SSMS): connect to  .\SQLEXPRESS  with
   Windows Authentication, open this file, press Execute (F5).
   Safe to re-run: it only creates what is missing and only inserts sample data
   into empty tables. To start completely fresh, see the optional RESET block
   at the bottom.

   Names (Products, Video_Games, Video_Game_UPC, Video_Title, Video_QuantityOnHand)
   come straight from the C# code. Other column names are inferred (see notes).
   No stored procedures are used by the app, so none are created.
   Sample data is made up (fake UPCs, whole-dollar prices) - not real inventory.
   ============================================================================ */

IF DB_ID(N'MadMaxGaming') IS NULL
    CREATE DATABASE MadMaxGaming;
GO

USE MadMaxGaming;
GO

/* ---------- Video_Games: the real inventory table (the app UPDATEs this) ---------- */
IF OBJECT_ID(N'dbo.Video_Games', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.Video_Games
    (
        Video_Game_UPC       VARCHAR(12)   NOT NULL,   -- grid column 0; WHERE Video_Game_UPC = '...'
        Video_Title          VARCHAR(100)  NOT NULL,   -- grid column 1; WHERE Video_Title = '...'
        Video_Platform       VARCHAR(40)   NOT NULL,   -- grid column 2 (name inferred)
        Video_Price          DECIMAL(6,2)  NOT NULL,   -- grid column 3 (name inferred)
        Video_QuantityOnHand INT           NOT NULL,   -- grid column 4
        Video_Game_ID        CHAR(4)       NOT NULL,   -- grid column 5: '0001'..'0010' picks the picture (name inferred)
        CONSTRAINT PK_Video_Games PRIMARY KEY (Video_Game_UPC),
        CONSTRAINT UQ_Video_Games_ID UNIQUE (Video_Game_ID),
        CONSTRAINT CK_Video_Games_Qty CHECK (Video_QuantityOnHand >= 0),
        CONSTRAINT CK_Video_Games_Price CHECK (Video_Price >= 0)
    );
END
GO

/* ---------- Customers (described in the README; no code reads it) ---------- */
IF OBJECT_ID(N'dbo.Customers', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.Customers
    (
        Customer_ID          INT IDENTITY(1,1) NOT NULL,
        Customer_First_Name  VARCHAR(50)       NOT NULL,
        Customer_Last_Name   VARCHAR(50)       NOT NULL,
        CONSTRAINT PK_Customers PRIMARY KEY (Customer_ID)
    );
END
GO

/* ---------- Orders (README: order ID, game UPC, order quantity, total cost) ---------- */
IF OBJECT_ID(N'dbo.Orders', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.Orders
    (
        Order_ID             INT IDENTITY(1,1) NOT NULL,
        Video_Game_UPC       VARCHAR(12)       NOT NULL,
        Order_Quantity       INT               NOT NULL,
        Order_Total_Cost     DECIMAL(8,2)      NOT NULL,
        CONSTRAINT PK_Orders PRIMARY KEY (Order_ID),
        CONSTRAINT FK_Orders_Video_Games FOREIGN KEY (Video_Game_UPC)
            REFERENCES dbo.Video_Games (Video_Game_UPC),
        CONSTRAINT CK_Orders_Qty CHECK (Order_Quantity > 0)
    );
END
GO

/* ---------- Products: the app's SELECT * FROM Products (shown in the shop grid).
   Built as a view over Video_Games so the grid and the inventory never disagree.
   Column ORDER matters: the code reads cells 0,1,3,4,5 by position. ---------- */
CREATE OR ALTER VIEW dbo.Products
AS
SELECT Video_Game_UPC,
       Video_Title,
       Video_Platform,
       Video_Price,
       Video_QuantityOnHand,
       Video_Game_ID
FROM   dbo.Video_Games;
GO

/* ---------- Sample data (only when the tables are empty) ---------- */
IF NOT EXISTS (SELECT 1 FROM dbo.Video_Games)
BEGIN
    INSERT INTO dbo.Video_Games
        (Video_Game_UPC, Video_Title, Video_Platform, Video_Price, Video_QuantityOnHand, Video_Game_ID)
    VALUES
        ('810000000011', 'Wasteland Racers',        'PlayStation 4', 40.00, 8,  '0001'),
        ('810000000028', 'Chrome Interceptor',      'Xbox One',      30.00, 5,  '0002'),
        ('810000000035', 'Dust Bowl Brawlers',      'Nintendo Switch', 50.00, 10, '0003'),
        ('810000000042', 'Thunderdome Tactics',     'PC',            25.00, 6,  '0004'),
        ('810000000059', 'Guzzoline Rush',          'PlayStation 4', 20.00, 12, '0005'),
        ('810000000066', 'War Rig Commander',       'Xbox One',      60.00, 4,  '0006'),
        ('810000000073', 'Citadel Siege',           'PC',            45.00, 7,  '0007'),
        ('810000000080', 'Fury Road Legends',       'Nintendo Switch', 55.00, 9, '0008'),
        ('810000000097', 'Savage Highway',          'PlayStation 5', 70.00, 3,  '0009'),
        ('810000000103', 'Last V8',                 'Xbox Series X', 65.00, 5,  '0010');
END
GO

IF NOT EXISTS (SELECT 1 FROM dbo.Customers)
BEGIN
    INSERT INTO dbo.Customers (Customer_First_Name, Customer_Last_Name)
    VALUES ('Max',    'Rockatansky'),
           ('Furiosa', 'Jabassa'),
           ('Nux',     'Lancer'),
           ('Immortan','Joe');
END
GO

IF NOT EXISTS (SELECT 1 FROM dbo.Orders)
BEGIN
    INSERT INTO dbo.Orders (Video_Game_UPC, Order_Quantity, Order_Total_Cost)
    VALUES ('810000000011', 1,  40.00),
           ('810000000066', 2, 120.00),
           ('810000000059', 3,  60.00),
           ('810000000097', 1,  70.00),
           ('810000000035', 2, 100.00);
END
GO

/* ---------- Quick check: should show 10 products, 4 customers, 5 orders ---------- */
SELECT 'Products' AS TableName, COUNT(*) AS Row_Count FROM dbo.Products
UNION ALL SELECT 'Customers', COUNT(*) FROM dbo.Customers
UNION ALL SELECT 'Orders',    COUNT(*) FROM dbo.Orders;
GO

/* ---------- OPTIONAL RESET (uncomment and run ONLY to wipe and start over) ----------
USE master;
ALTER DATABASE MadMaxGaming SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
DROP DATABASE MadMaxGaming;
-- then re-run this whole script
------------------------------------------------------------------------------------- */
