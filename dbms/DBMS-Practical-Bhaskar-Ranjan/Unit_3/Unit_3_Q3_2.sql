-- Name: Bhaskar Ranjan
-- Roll Number: RU-25-10383
-- Unit Number: 3
-- Question Number: 3.2
-- Practical Title: Retail Analytics Using Joins, Subqueries & Aggregates
-- Platform: PostgreSQL

DROP TABLE IF EXISTS Order_Item, Orders, Product, Customer CASCADE;

CREATE TABLE Customer (
    customer_id INT PRIMARY KEY,
    customer_name VARCHAR(60) NOT NULL,
    city VARCHAR(40)
);
CREATE TABLE Product (
    product_id INT PRIMARY KEY,
    product_name VARCHAR(60) NOT NULL,
    category VARCHAR(40),
    price NUMERIC(10,2) NOT NULL CHECK (price >= 0)
);
CREATE TABLE Orders (
    order_id INT PRIMARY KEY,
    customer_id INT REFERENCES Customer(customer_id),
    order_date DATE NOT NULL
);
CREATE TABLE Order_Item (
    order_id INT REFERENCES Orders(order_id),
    product_id INT REFERENCES Product(product_id),
    quantity INT NOT NULL CHECK (quantity > 0),
    PRIMARY KEY (order_id, product_id)
);

INSERT INTO Customer VALUES
(1, 'Aman', 'Bhilai'), (2, 'Neha', 'Durg'), (3, 'Raj', 'Raipur');
INSERT INTO Product VALUES
(101, 'Keyboard', 'Accessories', 800),
(102, 'Mouse', 'Accessories', 400),
(103, 'Monitor', 'Electronics', 7000),
(104, 'USB Cable', 'Accessories', 150);
INSERT INTO Orders VALUES
(1001, 1, '2026-11-05'), (1002, 2, '2026-11-18'),
(1003, 1, '2026-12-02'), (1004, 3, '2026-12-10');
INSERT INTO Order_Item VALUES
(1001, 101, 1), (1001, 102, 2),
(1002, 103, 1), (1003, 102, 1),
(1004, 101, 2);

-- 1. Customer-wise order totals.
SELECT c.customer_name, SUM(oi.quantity * p.price) AS total_spent
FROM Customer c
JOIN Orders o ON c.customer_id = o.customer_id
JOIN Order_Item oi ON o.order_id = oi.order_id
JOIN Product p ON oi.product_id = p.product_id
GROUP BY c.customer_id, c.customer_name
ORDER BY total_spent DESC;

-- 2. Products never ordered.
SELECT p.product_id, p.product_name
FROM Product p
LEFT JOIN Order_Item oi ON p.product_id = oi.product_id
WHERE oi.product_id IS NULL;

-- 3. Highest-value order.
SELECT o.order_id, SUM(oi.quantity * p.price) AS order_value
FROM Orders o
JOIN Order_Item oi ON o.order_id = oi.order_id
JOIN Product p ON oi.product_id = p.product_id
GROUP BY o.order_id
ORDER BY order_value DESC
LIMIT 1;

-- 4. Monthly revenue.
SELECT DATE_TRUNC('month', o.order_date)::date AS month,
       SUM(oi.quantity * p.price) AS revenue
FROM Orders o
JOIN Order_Item oi ON o.order_id = oi.order_id
JOIN Product p ON oi.product_id = p.product_id
GROUP BY DATE_TRUNC('month', o.order_date)
ORDER BY month;

-- 5. Category-wise sales.
SELECT p.category, SUM(oi.quantity * p.price) AS sales
FROM Product p JOIN Order_Item oi ON p.product_id = oi.product_id
GROUP BY p.category;

-- 6. Customers spending above the average customer spend (subquery).
SELECT c.customer_name, totals.total_spent
FROM Customer c
JOIN (
    SELECT o.customer_id, SUM(oi.quantity * p.price) AS total_spent
    FROM Orders o
    JOIN Order_Item oi ON o.order_id = oi.order_id
    JOIN Product p ON oi.product_id = p.product_id
    GROUP BY o.customer_id
) totals ON c.customer_id = totals.customer_id
WHERE totals.total_spent > (
    SELECT AVG(customer_total)
    FROM (
        SELECT SUM(oi2.quantity * p2.price) AS customer_total
        FROM Orders o2
        JOIN Order_Item oi2 ON o2.order_id = oi2.order_id
        JOIN Product p2 ON oi2.product_id = p2.product_id
        GROUP BY o2.customer_id
    ) average_data
);
