
USE q;
GO

-- =============================================
-- 1. Таблица Клиенты (Customer)
-- =============================================
CREATE TABLE Customer (
    CustomerID INT PRIMARY KEY IDENTITY(1,1),
    Name NVARCHAR(200) NOT NULL,
    Inn NVARCHAR(20),
    Adress NVARCHAR(300),
    Phone NVARCHAR(30),
    Salesman BIT DEFAULT 0,
    Buyer BIT DEFAULT 0
);
GO

-- =============================================
-- 2. Таблица Материалы и цены (MaterialPrice)
-- =============================================
CREATE TABLE MaterialPrice (
    MaterialPriceID INT PRIMARY KEY IDENTITY(1,1),
    Name NVARCHAR(150) NOT NULL,
    Code NVARCHAR(50),
    Quantity DECIMAL(10,4),
    Unit NVARCHAR(20)
);
GO

-- =============================================
-- 3. Таблица Спецификации
-- =============================================
CREATE TABLE Specification (
    SpecificationID INT PRIMARY KEY IDENTITY(1,1),
    ProductionID INT,
    Quantity DECIMAL(10,4) NOT NULL,
    Manufacturer NVARCHAR(200),
    MaterialPriceID INT,
    
    CONSTRAINT FK_Specification_MaterialPrice 
        FOREIGN KEY (MaterialPriceID) REFERENCES MaterialPrice(MaterialPriceID)
);
GO

-- =============================================
-- 4. Таблица Продукция
-- =============================================
CREATE TABLE Production (
    ProductionID INT PRIMARY KEY IDENTITY(1,1),
    Name NVARCHAR(150) NOT NULL,
    Code NVARCHAR(50),
    Quantity DECIMAL(10,4),
    Unit NVARCHAR(20),
    SpecificationID INT,
    
    CONSTRAINT FK_Production_Specification 
        FOREIGN KEY (SpecificationID) REFERENCES Specification(SpecificationID)
);
GO

-- =============================================
-- 5. Таблица Заказы (Order)
-- =============================================
CREATE TABLE [Order] (
    OrderID INT PRIMARY KEY IDENTITY(1,1),
    Executor NVARCHAR(200),                    -- Исполнитель (организация)
    CustomerID INT,
    ProductionID INT,
    Quantity DECIMAL(10,2) NOT NULL,
    Unit NVARCHAR(20),
    Price DECIMAL(12,2),
    Sum DECIMAL(12,2),
    
    CONSTRAINT FK_Order_Customer 
        FOREIGN KEY (CustomerID) REFERENCES Customer(CustomerID),
    
    CONSTRAINT FK_Order_Production 
        FOREIGN KEY (ProductionID) REFERENCES Production(ProductionID)
);
GO

-- =============================================
-- Индексы для ускорения поиска
-- =============================================
CREATE INDEX IX_Customer_Name ON Customer(Name);
CREATE INDEX IX_Production_Name ON Production(Name);
CREATE INDEX IX_Order_CustomerID ON [Order](CustomerID);
GO

PRINT 'База данных ProductionDB успешно создана!';