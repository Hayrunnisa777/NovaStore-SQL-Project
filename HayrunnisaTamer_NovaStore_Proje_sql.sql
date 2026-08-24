-- Once eski veritabanini temizleyip sifirdan olusturuyoruz
USE master;
GO

IF DB_ID('NovaStoreDB') IS NOT NULL
BEGIN
    ALTER DATABASE NovaStoreDB SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
    DROP DATABASE NovaStoreDB;
END
GO

-- Bolum 1: Tablo Olusturma
CREATE DATABASE NovaStoreDB;
GO

USE NovaStoreDB;
GO

CREATE TABLE Categories (
    CategoryID INT IDENTITY(1,1) PRIMARY KEY,
    CategoryName VARCHAR(50) NOT NULL
);
GO

CREATE TABLE Products (
    ProductID INT IDENTITY(1,1) PRIMARY KEY,
    ProductName VARCHAR(100) NOT NULL,
    Price DECIMAL(10,2) NOT NULL,
    Stock INT DEFAULT 0,
    CategoryID INT NOT NULL,
    CONSTRAINT FK_Products_Categories FOREIGN KEY (CategoryID) REFERENCES Categories(CategoryID)
);
GO

CREATE TABLE Customers (
    CustomerID INT IDENTITY(1,1) PRIMARY KEY,
    FullName VARCHAR(50) NOT NULL,
    City VARCHAR(20) NOT NULL,
    Email VARCHAR(100) NOT NULL UNIQUE
);
GO

CREATE TABLE Orders (
    OrderID INT IDENTITY(1,1) PRIMARY KEY,
    CustomerID INT NOT NULL,
    OrderDate DATETIME DEFAULT GETDATE(),
    TotalAmount DECIMAL(10,2) NOT NULL,
    CONSTRAINT FK_Orders_Customers FOREIGN KEY (CustomerID) REFERENCES Customers(CustomerID)
);
GO

CREATE TABLE OrderDetails (
    DetailID INT IDENTITY(1,1) PRIMARY KEY,
    OrderID INT NOT NULL,
    ProductID INT NOT NULL,
    Quantity INT NOT NULL,
    CONSTRAINT FK_OrderDetails_Orders FOREIGN KEY (OrderID) REFERENCES Orders(OrderID),
    CONSTRAINT FK_OrderDetails_Products FOREIGN KEY (ProductID) REFERENCES Products(ProductID)
);
GO

-- Bolum 2: Veri Girisi
INSERT INTO Categories (CategoryName) VALUES 
('Elektronik'),
('Giyim'),
('Kitap'),
('Kozmetik'),
('Ev ve Yasam');
GO

INSERT INTO Products (ProductName, Price, Stock, CategoryID) VALUES 
('Kablosuz Kulaklik', 1250.00, 15, 1),
('Akilli Saat', 3400.00, 8, 1),
('Bluetooth Hoparlor', 850.00, 25, 1),
('Oversize Tisort', 350.00, 50, 2),
('Kot Ceket', 1200.00, 12, 2),
('Spor Ayakkabi', 2100.00, 5, 2),
('Veri Tabani Mantigi', 180.00, 40, 3),
('Yapay Zeka Cagi', 220.00, 18, 3),
('Gunes Kremi', 450.00, 30, 4),
('Yuz Temizleme Jeli', 280.00, 9, 4),
('Calisma Masasi Lambasi', 620.00, 14, 5),
('Kahve Kupasi Seti', 310.00, 60, 5);
GO

INSERT INTO Customers (FullName, City, Email) VALUES 
('Ahmet Yilmaz', 'Istanbul', 'ahmet.yilmaz@email.com'),
('Ayse Kaya', 'Ankara', 'ayse.kaya@email.com'),
('Mehmet Demir', 'Izmir', 'mehmet.demir@email.com'),
('Fatma Celik', 'Bursa', 'fatma.celik@email.com'),
('Can Ozkan', 'Antalya', 'can.ozkan@email.com'),
('Zeynep Aydin', 'Trabzon', 'zeynep.aydin@email.com');
GO

INSERT INTO Orders (CustomerID, OrderDate, TotalAmount) VALUES 
(1, '2026-08-01 10:30:00', 4650.00),
(2, '2026-08-05 14:15:00', 1200.00),
(1, '2026-08-10 09:00:00', 450.00),
(3, '2026-08-12 16:45:00', 2100.00),
(4, '2026-08-15 11:20:00', 400.00),
(5, '2026-08-18 18:00:00', 3400.00),
(2, '2026-08-20 13:10:00', 1250.00),
(3, '2026-08-22 15:30:00', 930.00),
(6, '2026-08-23 17:00:00', 620.00);
GO

INSERT INTO OrderDetails (OrderID, ProductID, Quantity) VALUES 
(1, 1, 1),
(1, 2, 1),
(2, 5, 1),
(3, 9, 1),
(4, 6, 1),
(5, 7, 1),
(5, 8, 1),
(6, 2, 1),
(7, 1, 1),
(8, 12, 3),
(9, 11, 1);
GO

-- Bolum 3: Sorgulama ve Analiz
-- Soru 1: Stok miktari 20'den az olan urunler
SELECT ProductName, Stock 
FROM Products 
WHERE Stock < 20 
ORDER BY Stock DESC;
GO

-- Soru 2: Musteri siparis listesi
SELECT 
    c.FullName, 
    c.City, 
    o.OrderDate, 
    o.TotalAmount 
FROM Customers c
INNER JOIN Orders o ON c.CustomerID = o.CustomerID;
GO

-- Soru 3: Ahmet Yilmaz isimli musterinin aldigi urunler
SELECT 
    c.FullName,
    p.ProductName,
    p.Price,
    cat.CategoryName
FROM Customers c
INNER JOIN Orders o ON c.CustomerID = o.CustomerID
INNER JOIN OrderDetails od ON o.OrderID = od.OrderID
INNER JOIN Products p ON od.ProductID = p.ProductID
INNER JOIN Categories cat ON p.CategoryID = cat.CategoryID
WHERE c.FullName = 'Ahmet Yilmaz';
GO

-- Soru 4: Kategori bazli toplam urun sayisi
SELECT 
    cat.CategoryName, 
    COUNT(p.ProductID) AS UrunSayisi 
FROM Categories cat
LEFT JOIN Products p ON cat.CategoryID = p.CategoryID
GROUP BY cat.CategoryName;
GO

-- Soru 5: Musteri bazli toplam ciro siralamasi
SELECT 
    c.FullName, 
    SUM(o.TotalAmount) AS ToplamCiro 
FROM Customers c
INNER JOIN Orders o ON c.CustomerID = o.CustomerID
GROUP BY c.FullName
ORDER BY ToplamCiro DESC;
GO

-- Soru 6: Siparislerin uzerinden gecen gun sayisi
SELECT 
    OrderID, 
    OrderDate, 
    DATEDIFF(day, OrderDate, GETDATE()) AS GecenGunSayisi 
FROM Orders;
GO

-- Bolum 4: Ileri Seviye Nesneler
-- 1. View Olusturma
CREATE VIEW vw_SiparisOzet AS
SELECT 
    c.FullName AS MusteriAdi,
    o.OrderDate AS SiparisTarihi,
    p.ProductName AS UrunAdi,
    od.Quantity AS Adet
FROM Customers c
INNER JOIN Orders o ON c.CustomerID = o.CustomerID
INNER JOIN OrderDetails od ON o.OrderID = od.OrderID
INNER JOIN Products p ON od.ProductID = p.ProductID;
GO

-- 2. Yedekleme
BACKUP DATABASE NovaStoreDB
TO DISK = 'C:\Yedek\NovaStoreDB.bak' WITH INIT;
GO