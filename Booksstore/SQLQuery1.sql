DROP TABLE IF EXISTS Sales, Customers, Books;
CREATE DATABASE Bookstore;
GO
USE Bookstore;
GO

CREATE TABLE Books (
    BookId INT IDENTITY(1,1) PRIMARY KEY,
    Title NVARCHAR(200) NOT NULL,
    Author NVARCHAR(150) NOT NULL,
    PublicationYear INT,
    Price DECIMAL(10,2) NOT NULL,
    Stock INT NOT NULL DEFAULT 0
);
GO

CREATE TABLE Customers (
    CustomerId INT IDENTITY(1,1) PRIMARY KEY,
    Name NVARCHAR(150) NOT NULL,
    Email NVARCHAR(150) UNIQUE
);
GO

CREATE TABLE Sales (
    SaleId INT IDENTITY(1,1) PRIMARY KEY,
    BookId INT NOT NULL REFERENCES Books(BookId),
    CustomerId INT NOT NULL REFERENCES Customers(CustomerId),
    SaleDate DATE NOT NULL,
    Quantity INT NOT NULL CHECK (Quantity > 0)
);
GO

INSERT INTO Books (Title, Author, PublicationYear, Price, Stock) VALUES
(N'Мастер и Маргарита', N'Булгаков', 1967, 550.00, 12),
(N'Преступление и наказание', N'Достоевский', 1866, 480.00, 8),
(N'Капитанская дочка', N'Пушкин', 1836, 320.00, 20),
(N'Анна Каренина', N'Толстой', 1877, 510.00, 15),
(N'Тихий Дон', N'Шолохов', 1928, 690.00, 5);

INSERT INTO Customers (Name, Email) VALUES
(N'Анна Петрова', N'anna@mail.ru'),
(N'Игорь Смирнов', N'igor@mail.ru'),
(N'Мария Козлова', N'maria@mail.ru');

INSERT INTO Sales (BookId, CustomerId, SaleDate, Quantity) VALUES
(1, 1, '2026-11-05', 2),
(2, 1, '2026-11-20', 1),
(3, 2, '2026-12-01', 3),
(1, 3, '2026-12-03', 1),
(5, 2, '2026-12-05', 2);
 
 -- Сортировка книг по цене --
SELECT Title, Author, Price FROM Books
ORDER BY Price DESC;

-- Выввод три лучших книги по продоваемости --
SELECT TOP 3 Books.Title, SUM(Sales.Quantity) AS SoldTotal
FROM Sales
JOIN Books ON Books.BookId = Sales.BookId
GROUP BY Books.Title
ORDER BY SoldTotal DESC;

-- Вывод двух лучших покупателей книг в магазине --
SELECT TOP 2 Customers.Name, COUNT(Sales.SaleId) AS PurchasesCount
FROM Customers
JOIN Sales ON Sales.CustomerId = Customers.CustomerId
GROUP BY Customers.Name
ORDER BY PurchasesCount DESC;

-- Сумма денег полученных от каждого клиента --
SELECT Customers.Name, SUM(Sales.Quantity * Books.Price) AS TotalSpent
FROM Customers 
JOIN Sales ON Sales.CustomerId = Customers.CustomerId
JOIN Books ON Books.BookId = Sales.BookId
GROUP BY Customers.Name
ORDER BY TotalSpent DESC;

-- Книги которые никто не купил --
SELECT Books.Title, Books.Author
FROM Books
LEFT JOIN Sales  ON Sales.BookId = Books.BookId
WHERE Sales.SaleId IS NULL;

-- Месяцы с наибольшими продажами --
SELECT  YEAR(Sales.SaleDate)  AS SaleYear,
    MONTH(Sales.SaleDate) AS SaleMonth,
    SUM(Sales.Quantity) AS SoldTotal
FROM Sales
GROUP BY YEAR(Sales.SaleDate), MONTH(Sales.SaleDate)
ORDER BY SoldTotal DESC;
