-- Create Users Table
CREATE TABLE Users (
    UserID INT PRIMARY KEY,
    FirstName VARCHAR(100),
    LastName VARCHAR(100),
    Email VARCHAR(150),
    Role VARCHAR(50), -- e.g., Customer, Admin, Employee
    DateJoined DATETIME,
    IsActive BOOLEAN
);

-- Create Address Table
CREATE TABLE Addresses (
    AddressID INT PRIMARY KEY,
    UserID INT,
    StreetAddress VARCHAR(200),
    City VARCHAR(100),
    State VARCHAR(100),
    Country VARCHAR(100),
    PostalCode VARCHAR(20),
    FOREIGN KEY (UserID) REFERENCES Users(UserID) ON DELETE CASCADE
);

-- Create Products Table
CREATE TABLE Products (
    ProductID INT PRIMARY KEY,
    Name VARCHAR(150),
    Description TEXT,
    Price DECIMAL(10,2),
    CategoryID INT,
    IsAvailable BOOLEAN,
    StockQuantity INT
);

-- Create Categories Table
CREATE TABLE Categories (
    CategoryID INT PRIMARY KEY,
    CategoryName VARCHAR(100),
    ParentCategoryID INT,
    FOREIGN KEY (ParentCategoryID) REFERENCES Categories(CategoryID) ON DELETE CASCADE
);

-- Create Orders Table
CREATE TABLE Orders (
    OrderID INT PRIMARY KEY,
    UserID INT,
    OrderDate DATETIME,
    OrderStatus VARCHAR(50),
    TotalAmount DECIMAL(10,2),
    ShippingAddressID INT,
    PaymentID INT,
    FOREIGN KEY (UserID) REFERENCES Users(UserID),
    FOREIGN KEY (ShippingAddressID) REFERENCES Addresses(AddressID),
    FOREIGN KEY (PaymentID) REFERENCES Payments(PaymentID)
);

-- Create OrderDetails Table
CREATE TABLE OrderDetails (
    OrderDetailID INT PRIMARY KEY,
    OrderID INT,
    ProductID INT,
    Quantity INT,
    Price DECIMAL(10,2),
    TotalPrice DECIMAL(10,2),
    FOREIGN KEY (OrderID) REFERENCES Orders(OrderID),
    FOREIGN KEY (ProductID) REFERENCES Products(ProductID)
);

-- Create Payments Table
CREATE TABLE Payments (
    PaymentID INT PRIMARY KEY,
    PaymentType VARCHAR(50), -- e.g., Credit Card, PayPal
    PaymentStatus VARCHAR(50),
    Amount DECIMAL(10,2),
    PaymentDate DATETIME
);

-- Create Refunds Table
CREATE TABLE Refunds (
    RefundID INT PRIMARY KEY,
    OrderID INT,
    RefundAmount DECIMAL(10,2),
    RefundDate DATETIME,
    RefundReason VARCHAR(255),
    FOREIGN KEY (OrderID) REFERENCES Orders(OrderID)
);

-- Create ShippingMethods Table
CREATE TABLE ShippingMethods (
    ShippingMethodID INT PRIMARY KEY,
    ShippingMethodName VARCHAR(100),
    Cost DECIMAL(10,2)
);

-- Create Shipping Table
CREATE TABLE Shipping (
    ShippingID INT PRIMARY KEY,
    OrderID INT,
    ShippingMethodID INT,
    ShippingDate DATETIME,
    EstimatedArrival DATETIME,
    ActualArrival DATETIME,
    FOREIGN KEY (OrderID) REFERENCES Orders(OrderID),
    FOREIGN KEY (ShippingMethodID) REFERENCES ShippingMethods(ShippingMethodID)
);

-- Create CustomerServiceTickets Table
CREATE TABLE CustomerServiceTickets (
    TicketID INT PRIMARY KEY,
    UserID INT,
    IssueType VARCHAR(100),
    IssueDescription TEXT,
    Status VARCHAR(50), -- e.g., Open, Closed
    CreatedDate DATETIME,
    ResolvedDate DATETIME,
    FOREIGN KEY (UserID) REFERENCES Users(UserID)
);

-- Create Reviews Table
CREATE TABLE Reviews (
    ReviewID INT PRIMARY KEY,
    ProductID INT,
    UserID INT,
    Rating INT,
    ReviewText TEXT,
    CreatedDate DATETIME,
    FOREIGN KEY (ProductID) REFERENCES Products(ProductID),
    FOREIGN KEY (UserID) REFERENCES Users(UserID)
);

-- Create Inventory Table
CREATE TABLE Inventory (
    InventoryID INT PRIMARY KEY,
    ProductID INT,
    QuantityOnHand INT,
    LastRestocked DATETIME,
    FOREIGN KEY (ProductID) REFERENCES Products(ProductID)
);

-- Create RestockOrders Table
CREATE TABLE RestockOrders (
    RestockOrderID INT PRIMARY KEY,
    ProductID INT,
    QuantityOrdered INT,
    SupplierID INT,
    OrderDate DATETIME,
    ArrivalDate DATETIME,
    FOREIGN KEY (ProductID) REFERENCES Products(ProductID),
    FOREIGN KEY (SupplierID) REFERENCES Suppliers(SupplierID)
);

-- Create Suppliers Table
CREATE TABLE Suppliers (
    SupplierID INT PRIMARY KEY,
    Name VARCHAR(150),
    ContactName VARCHAR(150),
    ContactEmail VARCHAR(150),
    ContactPhone VARCHAR(50)
);

-- Create WishList Table
CREATE TABLE WishList (
    WishListID INT PRIMARY KEY,
    UserID INT,
    ProductID INT,
    DateAdded DATETIME,
    FOREIGN KEY (UserID) REFERENCES Users(UserID),
    FOREIGN KEY (ProductID) REFERENCES Products(ProductID)
);

-- Create Coupons Table
CREATE TABLE Coupons (
    CouponID INT PRIMARY KEY,
    Code VARCHAR(50),
    DiscountType VARCHAR(50), -- e.g., Percentage, Fixed Amount
    DiscountValue DECIMAL(10,2),
    ExpiryDate DATETIME
);

-- Create OrderCoupons Table
CREATE TABLE OrderCoupons (
    OrderCouponID INT PRIMARY KEY,
    OrderID INT,
    CouponID INT,
    DiscountApplied DECIMAL(10,2),
    FOREIGN KEY (OrderID) REFERENCES Orders(OrderID),
    FOREIGN KEY (CouponID) REFERENCES Coupons(CouponID)
);

-- Create Notifications Table
CREATE TABLE Notifications (
    NotificationID INT PRIMARY KEY,
    UserID INT,
    Message VARCHAR(255),
    NotificationType VARCHAR(50),
    IsRead BOOLEAN,
    CreatedAt DATETIME,
    FOREIGN KEY (UserID) REFERENCES Users(UserID)
);

-- Create AuditLogs Table
CREATE TABLE AuditLogs (
    LogID INT PRIMARY KEY,
    Action VARCHAR(255),
    AffectedTable VARCHAR(100),
    AffectedRecordID INT,
    ActionTimestamp DATETIME,
    PerformedBy INT, -- User who performed the action
    FOREIGN KEY (PerformedBy) REFERENCES Users(UserID)
);
