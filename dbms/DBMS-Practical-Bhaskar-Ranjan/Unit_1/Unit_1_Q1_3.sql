-- Name: Bhaskar Ranjan
-- Roll Number: RU-25_10383
-- Unit Number: 1
-- Question Number: 1.3
-- Practical Title: DBMS Selection & Data Management Case Study
-- Platform: PostgreSQL

-- Case: An online store replaces separate customer/product/order/payment files
-- with a centralized relational database.

DROP TABLE IF EXISTS Payment, Order_Item, Orders, Product, Customer CASCADE;

CREATE TABLE Customer (
    customer_id INT PRIMARY KEY,
    customer_name VARCHAR(60) NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL
);

CREATE TABLE Product (
    product_id INT PRIMARY KEY,
    product_name VARCHAR(60) NOT NULL,
    price NUMERIC(10,2) NOT NULL CHECK (price >= 0),
    stock INT NOT NULL CHECK (stock >= 0)
);

CREATE TABLE Orders (
    order_id INT PRIMARY KEY,
    customer_id INT NOT NULL REFERENCES Customer(customer_id),
    order_date DATE NOT NULL
);

CREATE TABLE Order_Item (
    order_id INT REFERENCES Orders(order_id),
    product_id INT REFERENCES Product(product_id),
    quantity INT NOT NULL CHECK (quantity > 0),
    PRIMARY KEY (order_id, product_id)
);

CREATE TABLE Payment (
    payment_id INT PRIMARY KEY,
    order_id INT NOT NULL UNIQUE REFERENCES Orders(order_id),
    amount NUMERIC(10,2) NOT NULL CHECK (amount >= 0),
    payment_status VARCHAR(20) NOT NULL
        CHECK (payment_status IN ('Pending', 'Paid', 'Failed'))
);

INSERT INTO Customer VALUES
(1, 'Aman Das', 'aman@example.com'),
(2, 'Neha Rao', 'neha@example.com');

INSERT INTO Product VALUES
(201, 'Keyboard', 799.00, 20),
(202, 'Mouse', 399.00, 35);

INSERT INTO Orders VALUES
(301, 1, '2026-12-20'),
(302, 2, '2026-12-21');

INSERT INTO Order_Item VALUES
(301, 201, 1),
(301, 202, 2),
(302, 202, 1);

INSERT INTO Payment VALUES
(401, 301, 1597.00, 'Paid'),
(402, 302, 399.00, 'Pending');

-- Order summary.
SELECT o.order_id, c.customer_name, o.order_date,
       SUM(oi.quantity * p.price) AS order_total
FROM Orders o
JOIN Customer c ON o.customer_id = c.customer_id
JOIN Order_Item oi ON o.order_id = oi.order_id
JOIN Product p ON oi.product_id = p.product_id
GROUP BY o.order_id, c.customer_name, o.order_date
ORDER BY o.order_id;

-- Case-study classification:
-- Operational data: customer, product, order and payment records.
-- Metadata: descriptions of tables, columns, constraints and data types.
-- Schema information: CREATE TABLE definitions and relationships.
-- A DBMS reduces duplicate data, enforces constraints, controls access,
-- supports concurrent users and provides backup/recovery facilities.
