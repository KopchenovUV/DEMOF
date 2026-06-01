
USE CoffeeShopDB;
GO

-- 1. Продукция
CREATE TABLE Product (
    id_product NVARCHAR(20) PRIMARY KEY,
    name NVARCHAR(100) NOT NULL,
    unit NVARCHAR(10) NOT NULL,
    price DECIMAL(10,2) NOT NULL
);
GO

-- 2. Материалы
CREATE TABLE Material (
    id_material NVARCHAR(20) PRIMARY KEY,
    name NVARCHAR(100) NOT NULL,
    unit NVARCHAR(10) NOT NULL,
    price DECIMAL(10,2) NOT NULL
);
GO

-- 3. Спецификация (нормы расхода)
CREATE TABLE Specification (
    id_spec INT IDENTITY(1,1) PRIMARY KEY,
    id_product NVARCHAR(20) NOT NULL,
    id_material NVARCHAR(20) NOT NULL,
    quantity DECIMAL(10,3) NOT NULL,
    CONSTRAINT FK_Spec_Product FOREIGN KEY (id_product) REFERENCES Product(id_product),
    CONSTRAINT FK_Spec_Material FOREIGN KEY (id_material) REFERENCES Material(id_material)
);
GO

-- 4. Заказчики
CREATE TABLE Customer (
    id_customer NVARCHAR(20) PRIMARY KEY,
    name NVARCHAR(100) NOT NULL,
    inn NVARCHAR(20) NULL,
    address NVARCHAR(200) NULL,
    phone NVARCHAR(20) NULL,
    is_salesman BIT NOT NULL,
    is_buyer BIT NOT NULL
);
GO

-- 5. Заказы
CREATE TABLE Orders (
    id_order INT IDENTITY(1,1) PRIMARY KEY,
    order_date DATE NOT NULL,
    id_customer NVARCHAR(20) NOT NULL,
    CONSTRAINT FK_Order_Customer FOREIGN KEY (id_customer) REFERENCES Customer(id_customer)
);
GO

-- 6. Состав заказа
CREATE TABLE OrderItem (
    id_order_item INT IDENTITY(1,1) PRIMARY KEY,
    id_order INT NOT NULL,
    id_product NVARCHAR(20) NOT NULL,
    quantity DECIMAL(10,2) NOT NULL,
    CONSTRAINT FK_OrderItem_Order FOREIGN KEY (id_order) REFERENCES Orders(id_order),
    CONSTRAINT FK_OrderItem_Product FOREIGN KEY (id_product) REFERENCES Product(id_product)
);
GO

-- 7. Производство
CREATE TABLE Production (
    id_production INT IDENTITY(1,1) PRIMARY KEY,
    production_date DATE NOT NULL,
    id_product NVARCHAR(20) NOT NULL,
    quantity DECIMAL(10,2) NOT NULL,
    CONSTRAINT FK_Production_Product FOREIGN KEY (id_product) REFERENCES Product(id_product)
);
GO

-- 8. Расход материалов в производстве
CREATE TABLE ProductionMaterial (
    id_prod_material INT IDENTITY(1,1) PRIMARY KEY,
    id_production INT NOT NULL,
    id_material NVARCHAR(20) NOT NULL,
    quantity_used DECIMAL(10,3) NOT NULL,
    CONSTRAINT FK_ProdMat_Production FOREIGN KEY (id_production) REFERENCES Production(id_production),
    CONSTRAINT FK_ProdMat_Material FOREIGN KEY (id_material) REFERENCES Material(id_material)
);
GO

-- ============================================
-- Импорт данных
-- ============================================

-- Заказчики (из Заказчики.json)
INSERT INTO Customer (id_customer, name, inn, address, phone, is_salesman, is_buyer) VALUES
('000000001', 'ООО "Поставка"', '', 'г.Пятигорск', '+79198634592', 1, 1),
('000000002', 'ООО "Кинотеатр Квант"', '26320045123', 'г. Железноводск, ул. Мира, 123', '+79884581555', 1, 0),
('000000003', 'ООО "Ромашка"', '4140784214', 'г. Омск, ул. Строителей, 294', '+79882584546', 0, 1),
('000000008', 'ООО "Новый JDTO"', '26320045111', 'г. Железноводсу', '+79884581555', 1, 0),
('000000009', 'ООО "Ипподром"', '5874045632', 'г. Уфа, ул. Набережная, 37', '+79627486389', 1, 1),
('000000010', 'ООО "Ассоль"', '2629011278', 'г. Калуга, ул. Пушкина, 94', '+79184572398', 0, 1);
GO

-- Продукция (из Цены.xlsx)
INSERT INTO Product (id_product, name, unit, price) VALUES
('НФ-00000001', 'Раф "Имбирный пряник" 400г.', 'шт', 450),
('НФ-00000002', 'Раф "Черный лес" 300г.', 'шт', 440),
('НФ-00000003', 'Эспрессо 450г.', 'шт', 320),
('НФ-00000004', 'Латте "Ваниль" 250г.', 'шт', 210),
('НФ-00000009', 'Американо', 'шт', 220),
('НФ-00000010', 'Сироп "Имбирный пряник"', 'кг', 550),
('НФ-00000011', 'Взбитые сливки', 'кг', 250);
GO

-- Материалы
INSERT INTO Material (id_material, name, unit, price) VALUES
('НФ-00000009', 'Американо', 'шт', 220),
('НФ-00000010', 'Сироп "Имбирный пряник"', 'кг', 550),
('НФ-00000011', 'Взбитые сливки', 'кг', 250);
GO

-- Спецификация (из Спецификация.xlsx)
INSERT INTO Specification (id_product, id_material, quantity) VALUES
('НФ-00000001', 'НФ-00000009', 0.15),
('НФ-00000001', 'НФ-00000010', 0.045),
('НФ-00000001', 'НФ-00000011', 0.3);
GO

-- Заказ покупателя (из Заказ покупателя.xlsx)
INSERT INTO Orders (order_date, id_customer) VALUES ('2025-06-09', '000000010');
GO

INSERT INTO OrderItem (id_order, id_product, quantity) VALUES
(1, 'НФ-00000001', 5),
(1, 'НФ-00000002', 4),
(1, 'НФ-00000003', 8),
(1, 'НФ-00000004', 10);
GO