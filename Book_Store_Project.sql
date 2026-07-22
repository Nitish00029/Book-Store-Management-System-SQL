CREATE TABLE Customers(
    Customer_ID INT PRIMARY KEY,
    Name VARCHAR(100),
    Email VARCHAR(100),
    Phone VARCHAR(20),
    City VARCHAR(50),
    Country VARCHAR(50)
);
CREATE TABLE Books(
    Book_ID INT PRIMARY KEY,
    Title VARCHAR(200),
    Author VARCHAR(100),
    Genre VARCHAR(50),
    Published_Year INT,
    Price DECIMAL(10,2),
    Stock INT
);
CREATE TABLE Orders(
    Order_ID INT PRIMARY KEY,
    Customer_ID INT,
    Book_ID INT,
    Order_Date DATE,
    Quantity INT,
    Total_Amount DECIMAL(10,2),

    FOREIGN KEY(Customer_ID)
    REFERENCES Customers(Customer_ID),

    FOREIGN KEY(Book_ID)
    REFERENCES Books(Book_ID)
);
 


-- =========================
-- Import Customers
-- =========================
LOAD DATA LOCAL INFILE 'C:/Users/vikas/Downloads/30 Day - SQL Practice Files- SD50 (1).zip/30 Day - SQL Practice Files'
INTO TABLE Customers
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 ROWS
(Customer_ID, Name, Email, Phone, City, Country);

-- =========================
-- Import Books
-- =========================
LOAD DATA LOCAL INFILE 'C:\Users\vikas\Downloads\30 Day - SQL Practice Files- SD50 (1)\30 Day - SQL Practice Files'
INTO TABLE Books
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 ROWS
(Book_ID, Title, Author, Genre, Published_Year, Price, Stock);

-- =========================
-- Import Orders
-- =========================
LOAD DATA LOCAL INFILE 'C:/Users/vikas/OneDrive/Desktop/nnnnnn/Orderss.csv'
INTO TABLE Orders
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 ROWS
(Order_ID, Customer_ID, Book_ID, Order_Date, Quantity, Total_Amount);

-- 1)Retrive all books in the "Fiction" Genre:
SELECT*FROM Books
WHERE Genre ='Fiction';

-- 2)Find books published after the year 1950:
SELECT*FROM Books
WHERE Published_Year >1950;

-- 3)List all customers from the canada:
SELECT*FROM Customers
WHERE Country ='Canada';

-- 4)Show orders placed in November 2023:

SELECT*FROM orders 
WHERE Order_date BETWEEN '2023-11-1' and '2023-11-30';

-- 5)Retive the total stock of books available:

SELECT sum(Stock) FROM Books;

-- 6)Find the details of the most expensive boook:

SELECT*FROM books
ORDER BY Price DESC LIMIT 1;

-- 7)Show all customers who ordered mor then 1 quantity of a book:

SELECT*FROM Orders 
WHERE Quantity >1;

-- 8)Retrive all orders where the total amount $20:
 
SELECT*FROM Orders 
WHERE TOtal_Amount >20;

-- 9)List all genres available in the books table:

SELECT DISTINCT(Genre) FROM books;

-- 10)Find the book with the lowest stock;

SELECT*FROM books
ORDER BY Stock LIMIT 1;  

-- 10)Calculate the total revenue generated from all orders: 

SELECT SUM(Total_amount) FROM Orders;

-- 11)Retrive the total number of books shold for each genre:

SELECT b.Genre,SUM(O.Quantity) as Total_Shold
FROM Books b
LEFT JOIN ORDERS o
ON b.Book_ID = o.Book_ID
GROUP BY b.Genre;

-- 12) Find the avrage price of book in the "Fantafy" Genre:

SELECT b.Genre, AVG(O.Total_Amount) AS AVG_Price
FROM Books b
JOIN Orders o
ON b.Book_ID = o.Book_ID
GROUP BY Genre
HAVING b.Genre = 'FANTASY';

-- 13) List customers who placed at least 2 orders:
 
SELECT c.Name  ,COUNT(o.customer_ID) AS Order_Count
FROM Customers c
JOIN Orders o
ON c.Customer_ID = o.Customer_ID
GROUP BY c.Name 
HAVING COUNT(o.customer_ID) >=2;

-- 14)Find the most frequently ordered book:
 
SELECT Book_ID, COUNT(Order_ID) AS ORDER_COUNT 
FROM ORDERS 
GROUP BY Book_id
ORDER BY ORDER_COUNT DESC
LIMIT 1;

-- 15)Show tha top 3 most expensive books of "Fantasy" Genre: 

SELECT*FROM Books
WHERE Genre = 'Fantasy'
ORDER BY Price DESC
LIMIT 3;

-- 16) Retrieve the total Quantity of books sold by each author: 

SELECT b.Author , SUM(o.Quantity) AS Total_sold
FROM Books b
JOIN Orders o
ON b.Book_ID = o.Book_ID
GROUP BY b.Author;

-- 17) List the citys where customer who spent over $300 are located; 

SELECT DISTINCT c.City ,o.Total_amount
FROM Customers c
JOIN Orders o
ON c.customer_ID = o.Customer_ID
WHERE o.Total_Amount >300;

-- 18)Find the customer who spent the most order:

 SELECT c.Name ,SUM(o.Total_Amount) AS Most_Spent
 FROM Customers c
 JOIN orders o
 ON c.customer_id = o.customer_id
 GROUP BY c.name
 ORDER BY Most_Spent DESC
 LIMIT 1;
-- 19) Calculate the stock remaining after fulfilling all orders:

SELECT b.book_id ,b.title,b.stock, COALESCE(SUM(O.quantity),0) AS order_quantity,
       b.stock - COALESCE(sum(o.quantity),0) AS Remaining_quantity
FROM books b
LEFT JOIN orders o
ON b.book_id = o.book_id
GROUP BY b.book_id
ORDER BY b.book_id;

-- 20)Find customers who spent more than the average spending of all customers.

SELECT c.Customer_ID,
       c.Name,
       SUM(o.Total_Amount) AS Total_Spent
FROM Customers c
JOIN Orders o
ON c.Customer_ID = o.Customer_ID
GROUP BY c.Customer_ID, c.Name
HAVING SUM(o.Total_Amount) >
(
    SELECT AVG(Total_Spent)
    FROM
    (
        SELECT SUM(Total_Amount) AS Total_Spent
        FROM Orders
        GROUP BY Customer_ID
    ) AS AvgSpend
); 

-- 21) Find books whose price is higher than the average price of all books:

SELECT Book_ID,
       Title,
       Price
FROM Books
WHERE Price >
(
    SELECT AVG(Price)
    FROM Books
);

-- 22)Find the Top 5 customers based on total purchase amount:

WITH Customer_Sales AS
(
    SELECT Customer_ID,
           SUM(Total_Amount) AS Total_Spent
    FROM Orders
    GROUP BY Customer_ID
)

SELECT c.Customer_ID,
       c.Name,
       cs.Total_Spent
FROM Customer_Sales cs
JOIN Customers c
ON cs.Customer_ID = c.Customer_ID
ORDER BY cs.Total_Spent DESC
LIMIT 5;

-- 23)Find genres generating more than ₹10,000 revenue:

WITH Genre_Revenue AS
(
    SELECT b.Genre,
           SUM(o.Total_Amount) AS Revenue
    FROM Orders o
    JOIN Books b
    ON o.Book_ID = b.Book_ID
    GROUP BY b.Genre
)

SELECT *
FROM Genre_Revenue
WHERE Revenue > 10000;

-- 23)Rank books according to total sales:

SELECT
    b.Book_ID,
    b.Title,
    SUM(o.Quantity) AS Total_Sold,
    RANK() OVER(
        ORDER BY SUM(o.Quantity) DESC
    ) AS Sales_Rank
FROM Books b
JOIN Orders o
ON b.Book_ID = o.Book_ID
GROUP BY b.Book_ID, b.Title;    
  
  
  