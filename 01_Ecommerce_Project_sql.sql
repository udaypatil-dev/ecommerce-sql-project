CREATE DATABASE ecommerce_db;
USE ecommerce_db;
SHOW DATABASES;
SHOW TABLES;

CREATE TABLE customers(
customer_id INT PRIMARY KEY AUTO_INCREMENT,
first_name VARCHAR(50) NOT NULL,
last_name VARCHAR(50)NOT NULL,
email VARCHAR(100),
city VARCHAR(50),
phone VARCHAR(15)
 );
 ALTER TABLE Customers
ADD COLUMN last_name VARCHAR(50);
DESC customers;
SHOW TABLES;

USE ecommerce_db;
DESC products;
CREATE TABLE products(
product_id INT PRIMARY KEY AUTO_INCREMENT,
product_name VARCHAR(100) NOT NULL,
category VARCHAR(50),
PRICE DECIMAL(10,2) NOT NULL,
stock_quantity INT DEFAULT 0
);

CREATE TABLE orders (
order_id INT PRIMARY KEY AUTO_INCREMENT,
customer_id INT,
order_date DATE,
total_amount DECIMAL(10,2),
order_status VARCHAR(30),

FOREIGN KEY (customer_id)
REFERENCES customers(customer_id)
);
DESC ORDERS;
SHOW TABLES;

CREATE TABLE order_details(
order_detail_id INT PRIMARY KEY AUTO_INCREMENT,
order_id INT NOT NULL,
product_id INT NOT NULL,
quantity INT NOT NULL,
price DECIMAL(10,2)NOT NULL,

FOREIGN KEY(order_id)
REFERENCES orders(order_id),

FOREIGN KEY(product_id)
REFERENCES products(product_id)
);
SHOW TABLES;

CREATE TABLE payments(
payment_id INT PRIMARY KEY AUTO_INCREMENT,
order_id INT NOT NULL,
payment_date DATE,
payment_method VARCHAR(30),
payment_status VARCHAR(30),
amount DECIMAL(10,2),

FOREIGN KEY (order_id)
REFERENCES orders(order_id)
);

INSERT INTO customers
(first_name, last_name, email, city, phone)
VALUES
('Uday','Patil','uday@gamil.com','Pune','8468877908'),
('Sairaj','Katkar','sairaj@gamil.com','Satara','8999801806'),
('Atharva','Malwadkar','atharva@gamil.com','Karnataka','7517484943'),
('Anuj','Zunjurike','anuj@gamil.com','Mulshi','9657965761'),
('Rushi','Chavan','rushi@gamil.com','Pune','7558525215');

USE ecommerce_db;
DESC customers;
ALTER TABLE customers
ADD column last_name VARCHAR(50)
AFTER first_name;

INSERT INTO orders
(customer_id,order_date,total_amount,order_status)
VALUES
(1,'2026-11-20',84998,'Delivered'),
(2,'2026-11-21',4999,'Shipped'),
(3,'2026-11-22',69999,'Pending'),
(4,'2026-11-23',29999,'Delivered'),
(5,'2026-11-24',1999,'Pending');
SELECT* FROM orders;
SELECT* FROM products;

INSERT INTO products
(product_name,category,price,stock_quantity)
VALUES
('iphone 17','Electonics',79999,10),
('Samsung S25','Electronics',69999,15),
('Nike Shoes','Fashion',4999,25),
('Apple Watch','Electronic',29999,8),
('Addidas T-Shirt','Fashion',1999,30);


INSERT INTO order_details
(order_id,product_id,quantity,price)
VALUES
(1,1,1,79999),
(1,3,1,4999),
(2,3,1,4999),
(3,2,1,69999),
(4,4,1,29999),
(5,5,1,1999);


INSERT INTO payments
(order_id,payment_method,payment_status,amount)
VALUES
(1,'UPI','Success',84998),
(2,'Credit Card','Success',4999),
(3,'Debit Card','Pending',69999),
(4,'UPI','Success',29999),
(5,'Cash','Pending',1999);

SELECT*FROM payments;
SELECT 
o.order_id,
o.customer_id,
o.order_date,
o.total_amount,
p.payment_method,
p.payment_status
From orders o
INNER JOIN payment p
ON o.order_id = p.order_id;

SELECT
c.customer_id,
c.first_name,
COUNT(o.order_id)AS total_orders,
SUM(o.total_amount)AS total_spent
FROM customers c
INNER JOIN orders o
ON c.customer_id = o.customer_id
GROUP BY c.customer_id, c.first_name;

SELECT 
c.customer_id,
c.first_name,
COUNT(o.order_id)AS total_orders,
SUM(o.total_amount) AS total_spent
FROM customers c
INNER JOIN orders o
ON c.customer_id = o.customer_id
GROUP BY
c.customer_id,
c.first_name
HAVING COUNT(o.order_id)>1;

WITH customer_spending AS(
SELECT
c.customer_id,
c.first_name,
SUM(o.total_amount)AS total_spent
FROM customers c
INNER JOIN orders o
ON c.customer_id=o.customer_id
GROUP BY
c.customer_id,
c.first_name
)
SELECT*
FROM customer_spending
WHERE total_spent>10000;

WITH customer_summary AS(
SELECT
customer_id,
COUNT(order_id)AS total_orders,
SUM(total_amount)AS total_spent
FROM orders
GROUP BY customer_id
)
SELECT
c.customer_id,
c.first_name,
c.last_name,
cs.total_orders,
cs.total_spent
FROM customers c
INNER JOIN customer_summary cs
ON c.customer_id = cs.customer_id;

SELECT 
order_id,
customer_id,
total_amount,
ROW_NUMBER()OVER(
ORDER BY total_amount DESC
)AS order_rank
FROM orders;

SELECT 
order_id,
customer_id,
total_amount,
RANK()OVER(
ORDER BY total_amount DESC
)AS order_rank
FROM orders;

SELECT 
order_id,
customer_id,
total_amount,
DENSE_RANK()OVER(
ORDER BY total_amount DESC
)AS order_rank
FROM orders;

SELECT
order_id,
product_id,
quantity,
price,
ROW_NUMBER()OVER(
PARTITION BY order_id
ORDER BY price DESC
)AS product_rank
FROM order_details;

CREATE VIEW customer_orders_view AS
SELECT
c.customer_id,
c.first_name,
c.last_name,
o.order_id,
o.order_date,
o.total_amount,
o.order_status
FROM customers c
INNER JOIN orders o
ON c.customer_id = o.customer_id;

 SELECT*
 FROM customer_orders_view;
 
 CREATE OR REPLACE VIEW Product_sales_view AS
 SELECT
 p.product_id,
 p.product_name,
 p.category,
 SUM(od.quantity)AS total_quantity_sold,
 SUM(od.quantity*od.price)AS total_sales
 FROM products p
 INNER JOIN order_details od
 ON p.product_id= od.product_id
 GROUP BY
 p.product_id,
 p.product_name,
 p.category;
 SELECT*
 FROM Product_sales_view;
 
 DELIMITER //

CREATE PROCEDURE GetAllOrders()
BEGIN
    SELECT
        o.order_id,
        c.first_name,
        c.last_name,
        o.order_date,
        o.total_amount,
        o.order_status
    FROM Orders o
    INNER JOIN Customers c
        ON o.customer_id = c.customer_id;
END //
 
DELIMITER ;
CALL GetAllOrders();

DELIMITER //

USE ecommerce_db;

DELIMITER //

USE ecommerce_db;

DELIMITER //

CREATE PROCEDURE GetCustomerOrders(
    IN p_customer_id INT
)
BEGIN
    SELECT
        order_id,
        customer_id,
        order_date,
        total_amount,
        order_status
    FROM orders
    WHERE customer_id = p_customer_id;
END //

USE ecommerce_db;
CALL GETCustomerOrders(1);

CALL GETAllOrders();

CALL GETCustomerOrders(2);

USE ecommerce_db;

SELECT 'Customers' AS table_name, COUNT(*) AS total_records
FROM Customers

UNION ALL

SELECT 'Products', COUNT(*)
FROM Products

UNION ALL

SELECT 'Orders', COUNT(*)
FROM Orders

UNION ALL

SELECT 'Order_Details', COUNT(*)
FROM Order_Details

UNION ALL

SELECT 'Payments', COUNT(*)
FROM Payments;

-- =====================================
-- CTE 1: CUSTOMER SPENDING ANALYSIS
-- =====================================

WITH Customer_Spending AS (
    SELECT
        c.customer_id,
        c.first_name,
        c.last_name,
        COUNT(o.order_id) AS total_orders,
        SUM(o.total_amount) AS total_spent
    FROM Customers AS c
    INNER JOIN Orders AS o
        ON c.customer_id = o.customer_id
    GROUP BY
        c.customer_id,
        c.first_name,
        c.last_name
)

SELECT *
FROM Customer_Spending
ORDER BY total_spent DESC;

-- =====================================
-- CTE 2: PRODUCT SALES ANALYSIS
-- =====================================

WITH Product_Sales AS (
    SELECT
        p.product_id,
        p.product_name,
        p.category,
        SUM(od.quantity) AS total_quantity_sold,
        SUM(od.quantity * od.price) AS total_revenue
    FROM Products p
    INNER JOIN Order_Details od
        ON p.product_id = od.product_id
    GROUP BY
        p.product_id,
        p.product_name,
        p.category
)

SELECT *
FROM Product_Sales
ORDER BY total_revenue DESC;

-- =====================================
-- CTE 3: ORDER STATUS ANALYSIS
-- =====================================

WITH Order_Status_Analysis AS (
    SELECT
        order_status,
        COUNT(order_id) AS total_orders,
        SUM(total_amount) AS total_revenue
    FROM Orders
    GROUP BY order_status
)

SELECT *
FROM Order_Status_Analysis
ORDER BY total_orders DESC;

-- =====================================
-- WINDOW FUNCTION 1: ROW_NUMBER
-- =====================================

SELECT
    order_id,
    customer_id,
    total_amount,
    order_status,
    ROW_NUMBER() OVER (
        ORDER BY total_amount DESC
    ) AS order_rank
FROM Orders;

-- =====================================
-- WINDOW FUNCTION 2: RANK
-- =====================================

SELECT
    order_id,
    customer_id,
    total_amount,
    RANK() OVER (
        ORDER BY total_amount DESC
    ) AS order_rank
FROM Orders;

-- =====================================
-- WINDOW FUNCTION 3: DENSE_RANK
-- =====================================

SELECT
    order_id,
    customer_id,
    total_amount,
    DENSE_RANK() OVER (
        ORDER BY total_amount DESC
    ) AS 'dense_rank'
FROM Orders;

-- =====================================
-- WINDOW FUNCTION 4: PARTITION BY
-- =====================================

SELECT
    order_id,
    customer_id,
    total_amount,
    ROW_NUMBER() OVER (
        PARTITION BY customer_id
        ORDER BY total_amount DESC
    ) AS customer_order_rank
FROM Orders;

-- =====================================
-- WINDOW FUNCTION 5: RUNNING TOTAL
-- =====================================

SELECT
    order_id,
    customer_id,
    total_amount,
    SUM(total_amount) OVER (
        ORDER BY order_id
    ) AS running_total
FROM Orders;

-- =====================================
-- WINDOW FUNCTION 6: LAG
-- =====================================

SELECT
    order_id,
    order_date,
    total_amount,
    LAG(total_amount) OVER (
        ORDER BY order_date
    ) AS previous_order_amount
FROM Orders;
-- =====================================
-- WINDOW FUNCTION 7: LEAD
-- =====================================

SELECT
    order_id,
    order_date,
    total_amount,
    LEAD(total_amount) OVER (
        ORDER BY order_date
    ) AS next_order_amount
FROM Orders;
-- =====================================
-- VIEW 1: CUSTOMER ORDER SUMMARY
-- =====================================

CREATE OR REPLACE VIEW Customer_Order_Summary AS
SELECT
    c.customer_id,
    c.first_name,
    c.last_name,
    COUNT(o.order_id) AS total_orders,
    SUM(o.total_amount) AS total_spent
FROM Customers c
LEFT JOIN Orders o
    ON c.customer_id = o.customer_id
GROUP BY
    c.customer_id,
    c.first_name,
    c.last_name;
    -- =====================================
-- VIEW 2: PRODUCT SALES SUMMARY
-- =====================================

CREATE OR REPLACE VIEW Product_Sales_Summary AS
SELECT
    p.product_id,
    p.product_name,
    p.category,
    SUM(od.quantity) AS total_quantity_sold,
    SUM(od.quantity * od.price) AS total_revenue
FROM Products p
INNER JOIN Order_Details od
    ON p.product_id = od.product_id
GROUP BY
    p.product_id,
    p.product_name,
    p.category;
    -- =====================================
-- VERIFY BOTH VIEWS
-- =====================================

SELECT * FROM Customer_Order_Summary;

SELECT * FROM Product_Sales_Summary;

-- =====================================
-- STORED PROCEDURE 1: GET ALL ORDERS
-- =====================================

DELIMITER //

CREATE PROCEDURE GetAllOrders()
BEGIN
    SELECT *
    FROM Orders;
END //

DELIMITER ;

CALL GetAllOrders();

-- =====================================
-- STORED PROCEDURE 2: GET CUSTOMER ORDERS
-- =====================================

DELIMITER //

CREATE PROCEDURE GetCustomerOrders(
    IN p_customer_id INT
)
BEGIN
    SELECT
        order_id,
        customer_id,
        order_date,
        total_amount,
        order_status
    FROM Orders
    WHERE customer_id = p_customer_id;
END //

DELIMITER ;

-- Test the procedure
CALL GetCustomerOrders(1);

-- =====================================
-- BUSINESS ANALYSIS 1: OVERALL BUSINESS PERFORMANCE
-- =====================================

SELECT
    COUNT(order_id) AS total_orders,
    SUM(total_amount) AS total_revenue,
    AVG(total_amount) AS average_order_value,
    MAX(total_amount) AS highest_order,
    MIN(total_amount) AS lowest_order
FROM Orders;
-- =====================================
-- BUSINESS ANALYSIS 2: REVENUE BY ORDER STATUS
-- =====================================

SELECT
    order_status,
    COUNT(order_id) AS total_orders,
    SUM(total_amount) AS total_revenue
FROM Orders
GROUP BY order_status
ORDER BY total_revenue DESC;

-- =====================================
-- BUSINESS ANALYSIS 3: TOP-SELLING PRODUCTS
-- =====================================

SELECT
    p.product_id,
    p.product_name,
    SUM(od.quantity) AS total_quantity_sold,
    SUM(od.quantity * od.price) AS total_revenue
FROM Products p
INNER JOIN Order_Details od
    ON p.product_id = od.product_id
GROUP BY
    p.product_id,
    p.product_name
ORDER BY total_quantity_sold DESC;

-- =====================================
-- BUSINESS ANALYSIS 4: MONTHLY REVENUE
-- =====================================

SELECT
    YEAR(order_date) AS order_year,
    MONTH(order_date) AS order_month,
    COUNT(order_id) AS total_orders,
    SUM(total_amount) AS monthly_revenue
FROM Orders
GROUP BY
    YEAR(order_date),
    MONTH(order_date)
ORDER BY
    order_year,
    order_month;
    
    -- =====================================
-- FINAL VALIDATION: TABLE RECORD COUNTS
-- =====================================

SELECT 'Customers' AS table_name, COUNT(*) AS total_records FROM Customers
UNION ALL
SELECT 'Products', COUNT(*) FROM Products
UNION ALL
SELECT 'Orders', COUNT(*) FROM Orders
UNION ALL
SELECT 'Order_Details', COUNT(*) FROM Order_Details
UNION ALL
SELECT 'Payments', COUNT(*) FROM Payments;

-- =====================================
-- DATA VALIDATION: CHECK DUPLICATE CUSTOMERS
-- =====================================

SELECT
    email,
    COUNT(*) AS duplicate_count
FROM Customers
GROUP BY email
HAVING COUNT(*) > 1;

-- =====================================
-- DATA VALIDATION: CHECK DUPLICATE PRODUCTS
-- =====================================

SELECT
    product_name,
    COUNT(*) AS duplicate_count
FROM Products
GROUP BY product_name
HAVING COUNT(*) > 1;

-- =====================================
-- DATA VALIDATION: CHECK DUPLICATE ORDER DETAILS
-- =====================================

SELECT
    order_id,
    product_id,
    COUNT(*) AS duplicate_count
FROM Order_Details
GROUP BY order_id, product_id
HAVING COUNT(*) > 1;

-- =====================================
-- DATA VALIDATION: CHECK INVALID PAYMENT ORDERS
-- =====================================

SELECT
    p.payment_id,
    p.order_id
FROM Payments AS p
LEFT JOIN Orders AS o
    ON p.order_id = o.order_id
WHERE o.order_id IS NULL;

-- =====================================
-- DATA VALIDATION: CHECK ORDER TOTALS
-- =====================================

SELECT
    o.order_id,
    o.total_amount AS order_total,
    SUM(od.quantity * od.price) AS calculated_total
FROM Orders AS o
INNER JOIN Order_Details AS od
    ON o.order_id = od.order_id
GROUP BY
    o.order_id,
    o.total_amount
HAVING o.total_amount <> SUM(od.quantity * od.price);

-- =====================================
-- DATA VALIDATION: CHECK NULL VALUES
-- =====================================

SELECT 'Customers' AS table_name, COUNT(*) AS null_records
FROM Customers
WHERE email IS NULL

UNION ALL

SELECT 'Products', COUNT(*)
FROM Products
WHERE product_name IS NULL OR price IS NULL

UNION ALL

SELECT 'Orders', COUNT(*)
FROM Orders
WHERE customer_id IS NULL OR total_amount IS NULL

UNION ALL

SELECT 'Payments', COUNT(*)
FROM Payments
WHERE order_id IS NULL OR amount IS NULL;

-- =====================================
-- DATA VALIDATION: CHECK INVALID VALUES
-- =====================================

SELECT 'Products' AS table_name, product_id AS record_id
FROM Products
WHERE price <= 0 OR stock_quantity < 0

UNION ALL

SELECT 'Orders', order_id
FROM Orders
WHERE total_amount <= 0

UNION ALL

SELECT 'Order_Details', order_detail_id
FROM Order_Details
WHERE quantity <= 0 OR price <= 0

UNION ALL

SELECT 'Payments', payment_id
FROM Payments
WHERE amount <= 0;

-- =====================================
-- DATA VALIDATION: CHECK ORDERS WITHOUT PAYMENTS
-- =====================================

SELECT
    o.order_id,
    o.total_amount,
    o.order_status
FROM Orders AS o
LEFT JOIN Payments AS p
    ON o.order_id = p.order_id
WHERE p.payment_id IS NULL;

-- =====================================
-- DATA VALIDATION: CHECK PAYMENT AMOUNTS
-- =====================================

SELECT
    o.order_id,
    o.total_amount AS order_total,
    SUM(p.amount) AS payment_total
FROM Orders AS o
INNER JOIN Payments AS p
    ON o.order_id = p.order_id
GROUP BY
    o.order_id,
    o.total_amount
HAVING o.total_amount <> SUM(p.amount);