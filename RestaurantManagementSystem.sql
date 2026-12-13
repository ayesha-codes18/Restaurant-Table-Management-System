
/* ============================================================
   RESTAURANT TABLE MANAGEMENT AND RESERVATION SYSTEM
   ============================================================ */

IF DB_ID(N'RestaurantManagementDB') IS NULL
    CREATE DATABASE RestaurantManagementDB;
GO
USE RestaurantManagementDB;
GO

/* ---------- 1. TABLES ---------- */
CREATE TABLE dbo.Users (
    UserID INT IDENTITY(1,1) PRIMARY KEY,
    FullName NVARCHAR(100) NOT NULL,
    Email NVARCHAR(150) NOT NULL UNIQUE,
    PasswordHash NVARCHAR(255) NOT NULL,
    Role NVARCHAR(20) NOT NULL CHECK (Role IN ('Admin','Staff','Manager')),
    IsActive BIT NOT NULL DEFAULT 1,
    CreatedAt DATETIME2 NOT NULL DEFAULT SYSDATETIME()
);
GO

CREATE TABLE dbo.Customers (
    CustomerID INT IDENTITY(1,1) PRIMARY KEY,
    FullName NVARCHAR(100) NOT NULL,
    Phone NVARCHAR(25) NOT NULL UNIQUE,
    Email NVARCHAR(150) NULL UNIQUE,
    CreatedAt DATETIME2 NOT NULL DEFAULT SYSDATETIME()
);
GO

CREATE TABLE dbo.RestaurantTables (
    TableID INT IDENTITY(1,1) PRIMARY KEY,
    TableNumber INT NOT NULL UNIQUE,
    Capacity INT NOT NULL CHECK (Capacity BETWEEN 1 AND 30),
    TableStatus NVARCHAR(20) NOT NULL DEFAULT 'Available'
        CHECK (TableStatus IN ('Available','Reserved','Occupied','Maintenance')),
    Location NVARCHAR(50) NULL
);
GO

CREATE TABLE dbo.Reservations (
    ReservationID INT IDENTITY(1,1) PRIMARY KEY,
    CustomerID INT NOT NULL,
    TableID INT NOT NULL,
    ReservationDate DATE NOT NULL,
    StartTime TIME NOT NULL,
    EndTime TIME NOT NULL,
    GuestCount INT NOT NULL CHECK (GuestCount > 0),
    ReservationStatus NVARCHAR(20) NOT NULL DEFAULT 'Pending'
        CHECK (ReservationStatus IN ('Pending','Confirmed','Completed','Cancelled','NoShow')),
    SpecialRequest NVARCHAR(500) NULL,
    CreatedAt DATETIME2 NOT NULL DEFAULT SYSDATETIME(),
    CONSTRAINT FK_Reservations_Customers FOREIGN KEY (CustomerID) REFERENCES dbo.Customers(CustomerID),
    CONSTRAINT FK_Reservations_Tables FOREIGN KEY (TableID) REFERENCES dbo.RestaurantTables(TableID),
    CONSTRAINT CK_Reservation_Time CHECK (EndTime > StartTime)
);
GO

CREATE TABLE dbo.MenuCategories (
    CategoryID INT IDENTITY(1,1) PRIMARY KEY,
    CategoryName NVARCHAR(80) NOT NULL UNIQUE,
    Description NVARCHAR(250) NULL
);
GO

CREATE TABLE dbo.MenuItems (
    MenuItemID INT IDENTITY(1,1) PRIMARY KEY,
    CategoryID INT NOT NULL,
    ItemName NVARCHAR(120) NOT NULL,
    Description NVARCHAR(300) NULL,
    Price DECIMAL(10,2) NOT NULL CHECK (Price >= 0),
    IsAvailable BIT NOT NULL DEFAULT 1,
    CONSTRAINT FK_MenuItems_Categories FOREIGN KEY (CategoryID) REFERENCES dbo.MenuCategories(CategoryID)
);
GO

CREATE TABLE dbo.Orders (
    OrderID INT IDENTITY(1,1) PRIMARY KEY,
    CustomerID INT NOT NULL,
    TableID INT NOT NULL,
    ReservationID INT NULL,
    OrderDate DATETIME2 NOT NULL DEFAULT SYSDATETIME(),
    OrderStatus NVARCHAR(20) NOT NULL DEFAULT 'Pending'
        CHECK (OrderStatus IN ('Pending','Preparing','Served','Completed','Cancelled')),
    CONSTRAINT FK_Orders_Customers FOREIGN KEY (CustomerID) REFERENCES dbo.Customers(CustomerID),
    CONSTRAINT FK_Orders_Tables FOREIGN KEY (TableID) REFERENCES dbo.RestaurantTables(TableID),
    CONSTRAINT FK_Orders_Reservations FOREIGN KEY (ReservationID) REFERENCES dbo.Reservations(ReservationID)
);
GO

CREATE TABLE dbo.OrderDetails (
    OrderDetailID INT IDENTITY(1,1) PRIMARY KEY,
    OrderID INT NOT NULL,
    MenuItemID INT NOT NULL,
    Quantity INT NOT NULL CHECK (Quantity > 0),
    UnitPrice DECIMAL(10,2) NOT NULL CHECK (UnitPrice >= 0),
    CONSTRAINT FK_OrderDetails_Orders FOREIGN KEY (OrderID) REFERENCES dbo.Orders(OrderID),
    CONSTRAINT FK_OrderDetails_MenuItems FOREIGN KEY (MenuItemID) REFERENCES dbo.MenuItems(MenuItemID)
);
GO

CREATE TABLE dbo.Payments (
    PaymentID INT IDENTITY(1,1) PRIMARY KEY,
    OrderID INT NOT NULL,
    Amount DECIMAL(10,2) NOT NULL CHECK (Amount > 0),
    PaymentMethod NVARCHAR(20) NOT NULL CHECK (PaymentMethod IN ('Cash','Card','Online')),
    PaymentStatus NVARCHAR(20) NOT NULL DEFAULT 'Paid'
        CHECK (PaymentStatus IN ('Pending','Paid','Failed','Refunded')),
    PaymentDate DATETIME2 NOT NULL DEFAULT SYSDATETIME(),
    CONSTRAINT FK_Payments_Orders FOREIGN KEY (OrderID) REFERENCES dbo.Orders(OrderID)
);
GO

CREATE TABLE dbo.PaymentDetails (
    PaymentDetailID INT IDENTITY(1,1) PRIMARY KEY,
    PaymentID INT NOT NULL,
    ReferenceNumber NVARCHAR(100) NULL,
    Notes NVARCHAR(250) NULL,
    CONSTRAINT FK_PaymentDetails_Payments FOREIGN KEY (PaymentID) REFERENCES dbo.Payments(PaymentID)
);
GO

CREATE TABLE dbo.TableStatusHistory (
    HistoryID INT IDENTITY(1,1) PRIMARY KEY,
    TableID INT NOT NULL,
    OldStatus NVARCHAR(20) NULL,
    NewStatus NVARCHAR(20) NOT NULL,
    ChangedAt DATETIME2 NOT NULL DEFAULT SYSDATETIME(),
    Remarks NVARCHAR(250) NULL,
    CONSTRAINT FK_TableHistory_Tables FOREIGN KEY (TableID) REFERENCES dbo.RestaurantTables(TableID)
);
GO

CREATE TABLE dbo.ReservationHistory (
    HistoryID INT IDENTITY(1,1) PRIMARY KEY,
    ReservationID INT NOT NULL,
    OldStatus NVARCHAR(20) NULL,
    NewStatus NVARCHAR(20) NOT NULL,
    ChangedAt DATETIME2 NOT NULL DEFAULT SYSDATETIME(),
    CONSTRAINT FK_ReservationHistory_Reservations FOREIGN KEY (ReservationID) REFERENCES dbo.Reservations(ReservationID)
);
GO

CREATE TABLE dbo.MenuItemImages (
    ImageID INT IDENTITY(1,1) PRIMARY KEY,
    MenuItemID INT NOT NULL,
    ImageURL NVARCHAR(500) NOT NULL,
    CONSTRAINT FK_MenuImages_MenuItems FOREIGN KEY (MenuItemID) REFERENCES dbo.MenuItems(MenuItemID)
);
GO

/* ---------- 2. SAMPLE DATA ---------- */
INSERT INTO dbo.Users (FullName,Email,PasswordHash,Role)
VALUES ('System Admin','admin@restaurant.com','demo_hash_admin','Admin'),
       ('Restaurant Staff','staff@restaurant.com','demo_hash_staff','Staff');

INSERT INTO dbo.Customers (FullName,Phone,Email)
VALUES ('Ali Khan','03001234567','ali@example.com'),
       ('Sara Ahmed','03007654321','sara@example.com'),
       ('Usman Malik','03111222333','usman@example.com');

INSERT INTO dbo.RestaurantTables (TableNumber,Capacity,TableStatus,Location)
VALUES (1,2,'Available','Window'),(2,4,'Available','Hall'),
       (3,6,'Available','Family Area'),(4,4,'Maintenance','Hall');

INSERT INTO dbo.MenuCategories (CategoryName,Description)
VALUES ('Fast Food','Burgers and sandwiches'),('Drinks','Cold and hot drinks'),
       ('Desserts','Sweet dishes');

INSERT INTO dbo.MenuItems (CategoryID,ItemName,Description,Price)
VALUES (1,'Chicken Burger','Grilled chicken burger',650),
       (1,'Zinger Burger','Crispy chicken burger',750),
       (2,'Fresh Juice','Seasonal fresh juice',250),
       (3,'Chocolate Cake','Chocolate slice',400);
GO

/* ---------- 3. TRIGGERS ---------- */
CREATE TRIGGER dbo.trg_TableStatusHistory
ON dbo.RestaurantTables
AFTER UPDATE
AS
BEGIN
    SET NOCOUNT ON;
    INSERT INTO dbo.TableStatusHistory(TableID,OldStatus,NewStatus,Remarks)
    SELECT i.TableID,d.TableStatus,i.TableStatus,'Table status updated'
    FROM inserted i
    JOIN deleted d ON d.TableID=i.TableID
    WHERE i.TableStatus <> d.TableStatus;
END;
GO

CREATE TRIGGER dbo.trg_ReservationHistory
ON dbo.Reservations
AFTER UPDATE
AS
BEGIN
    SET NOCOUNT ON;
    INSERT INTO dbo.ReservationHistory(ReservationID,OldStatus,NewStatus)
    SELECT i.ReservationID,d.ReservationStatus,i.ReservationStatus
    FROM inserted i
    JOIN deleted d ON d.ReservationID=i.ReservationID
    WHERE i.ReservationStatus <> d.ReservationStatus;
END;
GO

CREATE TRIGGER dbo.trg_CheckReservationCapacity
ON dbo.Reservations
AFTER INSERT, UPDATE
AS
BEGIN
    SET NOCOUNT ON;
    IF EXISTS (
        SELECT 1 FROM inserted i
        JOIN dbo.RestaurantTables t ON t.TableID=i.TableID
        WHERE i.GuestCount > t.Capacity
    )
    BEGIN
        RAISERROR('Guest count cannot exceed table capacity.',16,1);
        ROLLBACK TRANSACTION;
        RETURN;
    END;
END;
GO

/* ---------- 4. STORED PROCEDURES (12) ---------- */
CREATE PROCEDURE dbo.sp_AddCustomer
    @FullName NVARCHAR(100), @Phone NVARCHAR(25), @Email NVARCHAR(150)=NULL
AS
BEGIN
    SET NOCOUNT ON;
    IF EXISTS(SELECT 1 FROM dbo.Customers WHERE Phone=@Phone)
        THROW 50001,'Phone number already exists.',1;
    INSERT INTO dbo.Customers(FullName,Phone,Email) VALUES(@FullName,@Phone,@Email);
    SELECT SCOPE_IDENTITY() AS NewCustomerID;
END;
GO

CREATE PROCEDURE dbo.sp_AddRestaurantTable
    @TableNumber INT, @Capacity INT, @Location NVARCHAR(50)=NULL
AS
BEGIN
    SET NOCOUNT ON;
    IF EXISTS(SELECT 1 FROM dbo.RestaurantTables WHERE TableNumber=@TableNumber)
        THROW 50002,'Table number already exists.',1;
    INSERT INTO dbo.RestaurantTables(TableNumber,Capacity,Location)
    VALUES(@TableNumber,@Capacity,@Location);
END;
GO

CREATE PROCEDURE dbo.sp_AddMenuItem
    @CategoryID INT, @ItemName NVARCHAR(120), @Description NVARCHAR(300)=NULL, @Price DECIMAL(10,2)
AS
BEGIN
    SET NOCOUNT ON;
    IF NOT EXISTS(SELECT 1 FROM dbo.MenuCategories WHERE CategoryID=@CategoryID)
        THROW 50003,'Category does not exist.',1;
    INSERT INTO dbo.MenuItems(CategoryID,ItemName,Description,Price)
    VALUES(@CategoryID,@ItemName,@Description,@Price);
END;
GO

CREATE PROCEDURE dbo.sp_CreateReservation
    @CustomerID INT, @TableID INT, @ReservationDate DATE,
    @StartTime TIME, @EndTime TIME, @GuestCount INT, @SpecialRequest NVARCHAR(500)=NULL
AS
BEGIN
    SET NOCOUNT ON;
    IF NOT EXISTS(SELECT 1 FROM dbo.Customers WHERE CustomerID=@CustomerID)
        THROW 50004,'Customer not found.',1;
    IF NOT EXISTS(SELECT 1 FROM dbo.RestaurantTables WHERE TableID=@TableID AND TableStatus<>'Maintenance')
        THROW 50005,'Table not found or under maintenance.',1;
    IF @ReservationDate < CAST(GETDATE() AS DATE)
        THROW 50006,'Reservation date cannot be in the past.',1;
    IF @EndTime <= @StartTime OR @GuestCount <= 0
        THROW 50007,'Invalid reservation time or guest count.',1;
    IF EXISTS(SELECT 1 FROM dbo.RestaurantTables WHERE TableID=@TableID AND Capacity<@GuestCount)
        THROW 50008,'Table capacity is insufficient.',1;
    IF EXISTS (
        SELECT 1 FROM dbo.Reservations
        WHERE TableID=@TableID AND ReservationDate=@ReservationDate
          AND ReservationStatus IN ('Pending','Confirmed')
          AND @StartTime < EndTime AND @EndTime > StartTime
    )
        THROW 50009,'This table is already booked for the selected time.',1;

    INSERT INTO dbo.Reservations(CustomerID,TableID,ReservationDate,StartTime,EndTime,GuestCount,ReservationStatus,SpecialRequest)
    VALUES(@CustomerID,@TableID,@ReservationDate,@StartTime,@EndTime,@GuestCount,'Confirmed',@SpecialRequest);
    SELECT SCOPE_IDENTITY() AS NewReservationID;
END;
GO

CREATE PROCEDURE dbo.sp_UpdateReservationStatus
    @ReservationID INT, @NewStatus NVARCHAR(20)
AS
BEGIN
    SET NOCOUNT ON;
    IF NOT EXISTS(SELECT 1 FROM dbo.Reservations WHERE ReservationID=@ReservationID)
        THROW 50010,'Reservation not found.',1;
    IF @NewStatus NOT IN ('Pending','Confirmed','Completed','Cancelled','NoShow')
        THROW 50011,'Invalid reservation status.',1;
    UPDATE dbo.Reservations SET ReservationStatus=@NewStatus WHERE ReservationID=@ReservationID;
END;
GO

CREATE PROCEDURE dbo.sp_CancelReservation
    @ReservationID INT
AS
BEGIN
    SET NOCOUNT ON;
    IF NOT EXISTS(SELECT 1 FROM dbo.Reservations WHERE ReservationID=@ReservationID)
        THROW 50012,'Reservation not found.',1;
    UPDATE dbo.Reservations SET ReservationStatus='Cancelled'
    WHERE ReservationID=@ReservationID;
END;
GO

CREATE PROCEDURE dbo.sp_CreateOrder
    @CustomerID INT, @TableID INT, @ReservationID INT=NULL
AS
BEGIN
    SET NOCOUNT ON;
    IF NOT EXISTS(SELECT 1 FROM dbo.Customers WHERE CustomerID=@CustomerID)
        THROW 50013,'Customer not found.',1;
    IF NOT EXISTS(SELECT 1 FROM dbo.RestaurantTables WHERE TableID=@TableID)
        THROW 50014,'Table not found.',1;
    INSERT INTO dbo.Orders(CustomerID,TableID,ReservationID)
    VALUES(@CustomerID,@TableID,@ReservationID);
    UPDATE dbo.RestaurantTables SET TableStatus='Occupied' WHERE TableID=@TableID;
    SELECT SCOPE_IDENTITY() AS NewOrderID;
END;
GO

CREATE PROCEDURE dbo.sp_AddOrderItem
    @OrderID INT, @MenuItemID INT, @Quantity INT
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @Price DECIMAL(10,2);
    IF @Quantity<=0 THROW 50015,'Quantity must be greater than zero.',1;
    IF NOT EXISTS(SELECT 1 FROM dbo.Orders WHERE OrderID=@OrderID AND OrderStatus NOT IN ('Completed','Cancelled'))
        THROW 50016,'Active order not found.',1;
    SELECT @Price=Price FROM dbo.MenuItems WHERE MenuItemID=@MenuItemID AND IsAvailable=1;
    IF @Price IS NULL THROW 50017,'Menu item not found or unavailable.',1;
    INSERT INTO dbo.OrderDetails(OrderID,MenuItemID,Quantity,UnitPrice)
    VALUES(@OrderID,@MenuItemID,@Quantity,@Price);
END;
GO

CREATE PROCEDURE dbo.sp_RecordPayment
    @OrderID INT, @Amount DECIMAL(10,2), @PaymentMethod NVARCHAR(20),
    @ReferenceNumber NVARCHAR(100)=NULL
AS
BEGIN
    SET NOCOUNT ON;
    IF NOT EXISTS(SELECT 1 FROM dbo.Orders WHERE OrderID=@OrderID)
        THROW 50018,'Order not found.',1;
    IF @Amount<=0 THROW 50019,'Payment amount must be positive.',1;
    INSERT INTO dbo.Payments(OrderID,Amount,PaymentMethod,PaymentStatus)
    VALUES(@OrderID,@Amount,@PaymentMethod,'Paid');
    DECLARE @PaymentID INT= SCOPE_IDENTITY();
    INSERT INTO dbo.PaymentDetails(PaymentID,ReferenceNumber)
    VALUES(@PaymentID,@ReferenceNumber);
    SELECT @PaymentID AS NewPaymentID;
END;
GO

CREATE PROCEDURE dbo.sp_CompleteOrder
    @OrderID INT
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @TableID INT;
    SELECT @TableID=TableID FROM dbo.Orders WHERE OrderID=@OrderID;
    IF @TableID IS NULL THROW 50020,'Order not found.',1;
    UPDATE dbo.Orders SET OrderStatus='Completed' WHERE OrderID=@OrderID;
    UPDATE dbo.RestaurantTables SET TableStatus='Available' WHERE TableID=@TableID;
END;
GO

CREATE PROCEDURE dbo.sp_GetCustomerOrderHistory
    @CustomerID INT
AS
BEGIN
    SET NOCOUNT ON;
    SELECT o.OrderID,o.OrderDate,o.OrderStatus,
           SUM(od.Quantity*od.UnitPrice) AS OrderTotal
    FROM dbo.Orders o
    LEFT JOIN dbo.OrderDetails od ON od.OrderID=o.OrderID
    WHERE o.CustomerID=@CustomerID
    GROUP BY o.OrderID,o.OrderDate,o.OrderStatus
    ORDER BY o.OrderDate DESC;
END;
GO

CREATE PROCEDURE dbo.sp_GetDailySales
    @SalesDate DATE
AS
BEGIN
    SET NOCOUNT ON;
    SELECT CAST(PaymentDate AS DATE) AS SalesDate,
           COUNT(*) AS PaymentCount,SUM(Amount) AS TotalSales
    FROM dbo.Payments
    WHERE CAST(PaymentDate AS DATE)=@SalesDate AND PaymentStatus='Paid'
    GROUP BY CAST(PaymentDate AS DATE);
END;
GO

/* ---------- 5. FUNCTIONS (10) ---------- */
/* Scalar functions (4) */
CREATE FUNCTION dbo.fn_GetOrderTotal(@OrderID INT)
RETURNS DECIMAL(12,2)
AS
BEGIN
    DECLARE @Total DECIMAL(12,2);
    SELECT @Total=ISNULL(SUM(Quantity*UnitPrice),0)
    FROM dbo.OrderDetails WHERE OrderID=@OrderID;
    RETURN @Total;
END;
GO

CREATE FUNCTION dbo.fn_GetCustomerReservationCount(@CustomerID INT)
RETURNS INT
AS
BEGIN
    DECLARE @Total INT;
    SELECT @Total=COUNT(*) FROM dbo.Reservations WHERE CustomerID=@CustomerID;
    RETURN ISNULL(@Total,0);
END;
GO

CREATE FUNCTION dbo.fn_GetPaidAmount(@OrderID INT)
RETURNS DECIMAL(12,2)
AS
BEGIN
    DECLARE @Total DECIMAL(12,2);
    SELECT @Total=ISNULL(SUM(Amount),0) FROM dbo.Payments
    WHERE OrderID=@OrderID AND PaymentStatus='Paid';
    RETURN @Total;
END;
GO

CREATE FUNCTION dbo.fn_GetTableCapacity(@TableID INT)
RETURNS INT
AS
BEGIN
    DECLARE @Capacity INT;
    SELECT @Capacity=Capacity FROM dbo.RestaurantTables WHERE TableID=@TableID;
    RETURN ISNULL(@Capacity,0);
END;
GO

/* Inline table-valued functions (3) */
CREATE FUNCTION dbo.fn_AvailableTables(@RequiredCapacity INT)
RETURNS TABLE
AS
RETURN
(
    SELECT TableID,TableNumber,Capacity,Location
    FROM dbo.RestaurantTables
    WHERE TableStatus='Available' AND Capacity>=@RequiredCapacity
);
GO

CREATE FUNCTION dbo.fn_CustomerReservations(@CustomerID INT)
RETURNS TABLE
AS
RETURN
(
    SELECT r.ReservationID,r.ReservationDate,r.StartTime,r.EndTime,
           r.GuestCount,r.ReservationStatus,t.TableNumber
    FROM dbo.Reservations r
    JOIN dbo.RestaurantTables t ON t.TableID=r.TableID
    WHERE r.CustomerID=@CustomerID
);
GO

CREATE FUNCTION dbo.fn_MenuByCategory(@CategoryID INT)
RETURNS TABLE
AS
RETURN
(
    SELECT MenuItemID,ItemName,Description,Price,IsAvailable
    FROM dbo.MenuItems WHERE CategoryID=@CategoryID
);
GO

/* Multi-statement table-valued functions (3) */
CREATE FUNCTION dbo.fn_OrderDetailsReport(@OrderID INT)
RETURNS @Result TABLE
(
    ItemName NVARCHAR(120), Quantity INT, UnitPrice DECIMAL(10,2), LineTotal DECIMAL(12,2)
)
AS
BEGIN
    INSERT INTO @Result
    SELECT m.ItemName,d.Quantity,d.UnitPrice,d.Quantity*d.UnitPrice
    FROM dbo.OrderDetails d
    JOIN dbo.MenuItems m ON m.MenuItemID=d.MenuItemID
    WHERE d.OrderID=@OrderID;
    RETURN;
END;
GO

CREATE FUNCTION dbo.fn_DailySalesReport(@FromDate DATE,@ToDate DATE)
RETURNS @Result TABLE
(
    SalesDate DATE, NumberOfPayments INT, TotalSales DECIMAL(12,2)
)
AS
BEGIN
    INSERT INTO @Result
    SELECT CAST(PaymentDate AS DATE),COUNT(*),SUM(Amount)
    FROM dbo.Payments
    WHERE PaymentStatus='Paid' AND CAST(PaymentDate AS DATE) BETWEEN @FromDate AND @ToDate
    GROUP BY CAST(PaymentDate AS DATE);
    RETURN;
END;
GO

CREATE FUNCTION dbo.fn_MenuSalesReport(@FromDate DATE,@ToDate DATE)
RETURNS @Result TABLE
(
    MenuItemID INT, ItemName NVARCHAR(120), UnitsSold INT, Revenue DECIMAL(12,2)
)
AS
BEGIN
    INSERT INTO @Result
    SELECT m.MenuItemID,m.ItemName,SUM(od.Quantity),
           SUM(od.Quantity*od.UnitPrice)
    FROM dbo.OrderDetails od
    JOIN dbo.MenuItems m ON m.MenuItemID=od.MenuItemID
    JOIN dbo.Orders o ON o.OrderID=od.OrderID
    WHERE CAST(o.OrderDate AS DATE) BETWEEN @FromDate AND @ToDate
      AND o.OrderStatus<>'Cancelled'
    GROUP BY m.MenuItemID,m.ItemName;
    RETURN;
END;
GO

/* ---------- 6. VIEWS ---------- */
CREATE VIEW dbo.vw_ReservationDetails
AS
SELECT r.ReservationID,c.FullName AS CustomerName,c.Phone,
       t.TableNumber,t.Capacity,r.ReservationDate,r.StartTime,r.EndTime,
       r.GuestCount,r.ReservationStatus
FROM dbo.Reservations r
JOIN dbo.Customers c ON c.CustomerID=r.CustomerID
JOIN dbo.RestaurantTables t ON t.TableID=r.TableID;
GO

CREATE VIEW dbo.vw_OrderSummary
AS
SELECT o.OrderID,c.FullName AS CustomerName,t.TableNumber,o.OrderDate,
       o.OrderStatus,ISNULL(SUM(od.Quantity*od.UnitPrice),0) AS OrderTotal
FROM dbo.Orders o
JOIN dbo.Customers c ON c.CustomerID=o.CustomerID
JOIN dbo.RestaurantTables t ON t.TableID=o.TableID
LEFT JOIN dbo.OrderDetails od ON od.OrderID=o.OrderID
GROUP BY o.OrderID,c.FullName,t.TableNumber,o.OrderDate,o.OrderStatus;
GO

CREATE VIEW dbo.vw_MenuWithCategory
AS
SELECT m.MenuItemID,m.ItemName,c.CategoryName,m.Description,m.Price,m.IsAvailable
FROM dbo.MenuItems m
JOIN dbo.MenuCategories c ON c.CategoryID=m.CategoryID;
GO

CREATE VIEW dbo.vw_PaymentReport
AS
SELECT p.PaymentID,p.OrderID,c.FullName AS CustomerName,p.Amount,
       p.PaymentMethod,p.PaymentStatus,p.PaymentDate
FROM dbo.Payments p
JOIN dbo.Orders o ON o.OrderID=p.OrderID
JOIN dbo.Customers c ON c.CustomerID=o.CustomerID;
GO

/* ---------- 7. TEST QUERIES ---------- */
SELECT * FROM dbo.Customers;
SELECT * FROM dbo.RestaurantTables;
SELECT * FROM dbo.MenuItems;
SELECT * FROM dbo.vw_MenuWithCategory;
SELECT * FROM dbo.vw_ReservationDetails;
SELECT * FROM dbo.vw_OrderSummary;
SELECT * FROM dbo.vw_PaymentReport;

-- Procedure tests (uncomment and run individually)
-- EXEC dbo.sp_AddCustomer 'Hina Noor','03009998877','hina@example.com';
-- EXEC dbo.sp_AddRestaurantTable 5,4,'Terrace';
-- EXEC dbo.sp_AddMenuItem 1,'Beef Burger','Classic beef burger',850;
-- EXEC dbo.sp_CreateReservation 1,1,'2026-12-20','18:00','19:30',2,'Window seat';
-- EXEC dbo.sp_UpdateReservationStatus 1,'Confirmed';
-- EXEC dbo.sp_CancelReservation 1;
-- EXEC dbo.sp_CreateOrder 1,1,NULL;
-- EXEC dbo.sp_AddOrderItem 1,1,2;
-- EXEC dbo.sp_RecordPayment 1,1300,'Cash',NULL;
-- EXEC dbo.sp_CompleteOrder 1;
-- EXEC dbo.sp_GetCustomerOrderHistory 1;
-- EXEC dbo.sp_GetDailySales '2026-12-13';

-- Function tests
SELECT dbo.fn_GetOrderTotal(1) AS OrderTotal;
SELECT dbo.fn_GetCustomerReservationCount(1) AS ReservationCount;
SELECT dbo.fn_GetPaidAmount(1) AS PaidAmount;
SELECT dbo.fn_GetTableCapacity(1) AS TableCapacity;
SELECT * FROM dbo.fn_AvailableTables(2);
SELECT * FROM dbo.fn_CustomerReservations(1);
SELECT * FROM dbo.fn_MenuByCategory(1);
SELECT * FROM dbo.fn_OrderDetailsReport(1);
SELECT * FROM dbo.fn_DailySalesReport('2026-01-01','2026-12-31');
SELECT * FROM dbo.fn_MenuSalesReport('2026-01-01','2026-12-31');

-- Trigger tests
-- UPDATE dbo.RestaurantTables SET TableStatus='Occupied' WHERE TableID=1;
-- UPDATE dbo.Reservations SET ReservationStatus='Cancelled' WHERE ReservationID=1;
GO
