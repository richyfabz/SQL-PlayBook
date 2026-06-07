-- =============================================================
-- FILE: 03_queries/queries.sql
-- CONCEPT: SELECT Queries — Filtering, Sorting, Limiting
-- Keywords: SELECT, WHERE, ORDER BY, LIMIT, LIKE, IN, BETWEEN,
--           IS NULL, DISTINCT, CASE, aliases
-- =============================================================

USE shopdb;

-- =============================================================
-- 1. Basic SELECT
-- =============================================================

-- All columns (use sparingly — avoid SELECT * in production)
SELECT * FROM products;

-- Specific columns with aliases
SELECT
    product_id,
    name          AS product_name,
    price         AS price_naira,
    stock_qty     AS stock
FROM products;

-- =============================================================
-- 2. WHERE — Filter rows
-- =============================================================

-- Exact match
SELECT * FROM customers WHERE city = 'Lagos';

-- Comparison operators
SELECT name, price FROM products WHERE price > 100000;

-- Multiple conditions with AND / OR
SELECT * FROM customers
WHERE city = 'Lagos' AND is_active = 1;

SELECT * FROM orders
WHERE status = 'cancelled' OR status = 'pending';

-- =============================================================
-- 3. IN — Match against a list of values (cleaner than many ORs)
-- =============================================================

SELECT * FROM orders
WHERE status IN ('delivered', 'shipped');

-- NOT IN
SELECT * FROM customers
WHERE state NOT IN ('Lagos', 'FCT');

-- =============================================================
-- 4. BETWEEN — Range filter (inclusive on both ends)
-- =============================================================

SELECT name, price FROM products
WHERE price BETWEEN 10000 AND 100000;

-- Works on dates too
SELECT order_id, order_date FROM orders
WHERE order_date BETWEEN '2024-01-01' AND '2024-03-31';

-- =============================================================
-- 5. LIKE — Pattern matching on strings
-- =============================================================

-- % = any number of characters, _ = exactly one character
SELECT full_name, email FROM customers
WHERE full_name LIKE 'A%';          -- names starting with A

SELECT full_name FROM customers
WHERE full_name LIKE '%la%';        -- names containing 'la'

SELECT email FROM customers
WHERE email LIKE '____@%';          -- emails where local part is exactly 4 chars

-- =============================================================
-- 6. IS NULL / IS NOT NULL
-- =============================================================

-- Find products with no category assigned
SELECT name FROM products WHERE category_id IS NULL;

-- Customers who have placed at least one order
SELECT full_name FROM customers
WHERE customer_id IN (SELECT DISTINCT customer_id FROM orders);

-- =============================================================
-- 7. DISTINCT — Remove duplicate values
-- =============================================================

-- All unique cities customers come from
SELECT DISTINCT city FROM customers ORDER BY city;

-- Unique states with active customers
SELECT DISTINCT state FROM customers WHERE is_active = 1;

-- =============================================================
-- 8. ORDER BY — Sort results
-- =============================================================

-- Ascending (default)
SELECT name, price FROM products ORDER BY price ASC;

-- Descending
SELECT name, price FROM products ORDER BY price DESC;

-- Multiple sort columns
SELECT full_name, city, state FROM customers
ORDER BY state ASC, full_name ASC;

-- =============================================================
-- 9. LIMIT & OFFSET — Pagination
-- =============================================================

-- Top 5 most expensive products
SELECT name, price FROM products
ORDER BY price DESC
LIMIT 5;

-- Page 2 of results (5 per page → skip first 5, take next 5)
SELECT name, price FROM products
ORDER BY price DESC
LIMIT 5 OFFSET 5;

-- =============================================================
-- 10. CASE — Conditional logic inside a query
-- =============================================================

-- Label products by price tier
SELECT
    name,
    price,
    CASE
        WHEN price >= 500000 THEN 'Premium'
        WHEN price >= 100000 THEN 'Mid-range'
        ELSE 'Budget'
    END AS price_tier
FROM products
ORDER BY price DESC;

-- Flag customers by activity
SELECT
    full_name,
    CASE is_active
        WHEN 1 THEN 'Active'
        ELSE 'Inactive'
    END AS status
FROM customers;

-- =============================================================
-- 11. Computed columns & String functions
-- =============================================================

-- Calculate revenue per order item
SELECT
    item_id,
    quantity,
    unit_price,
    quantity * unit_price AS line_total
FROM order_items;

-- Combine first name + city
SELECT
    CONCAT(full_name, ' (', city, ')') AS display_name
FROM customers;

-- Uppercase / lowercase
SELECT UPPER(full_name) AS name_upper FROM customers LIMIT 3;

-- String length
SELECT full_name, LENGTH(full_name) AS name_length
FROM customers
ORDER BY name_length DESC;

-- =============================================================
-- 12. Date functions
-- =============================================================

-- Extract year from order date
SELECT order_id, YEAR(order_date) AS order_year FROM orders;

-- Orders placed in Q1 2024
SELECT * FROM orders
WHERE YEAR(order_date) = 2024 AND MONTH(order_date) BETWEEN 1 AND 3;

-- Days since signup
SELECT full_name, DATEDIFF(CURDATE(), signup_date) AS days_since_signup
FROM customers
ORDER BY days_since_signup DESC;
