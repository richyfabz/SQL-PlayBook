-- =============================================================
-- FILE: 02_dml/dml.sql
-- CONCEPT: Data Manipulation Language (DML)
-- Commands: INSERT, UPDATE, DELETE, REPLACE, INSERT ... ON DUPLICATE KEY
-- =============================================================

USE shopdb;

-- =============================================================
-- 1. INSERT — Add new rows
-- =============================================================

-- Single row insert (explicit columns — always do this, never rely on column order)
INSERT INTO customers (full_name, email, city, state, signup_date)
VALUES ('Zara Yusuf', 'zara@email.com', 'Abuja', 'FCT', '2024-06-01');

-- Multi-row insert (one statement, much faster than multiple inserts)
INSERT INTO products (name, category_id, price, stock_qty)
VALUES
    ('Bluetooth Speaker',  2,  35000.00, 45),
    ('Coffee Table',       7,  62000.00, 18),
    ('Women Sneakers',     6,  22000.00, 90);

-- Insert from a SELECT (copy rows from one table/query into another)
CREATE TABLE IF NOT EXISTS vip_customers (
    customer_id  INT PRIMARY KEY,
    full_name    VARCHAR(100),
    total_spent  DECIMAL(12,2)
);

INSERT INTO vip_customers (customer_id, full_name, total_spent)
SELECT
    c.customer_id,
    c.full_name,
    SUM(oi.quantity * oi.unit_price) AS total_spent
FROM customers c
JOIN orders o     ON c.customer_id = o.customer_id
JOIN order_items oi ON o.order_id  = oi.order_id
GROUP BY c.customer_id, c.full_name
HAVING total_spent >= 500000;

-- =============================================================
-- 2. INSERT ... ON DUPLICATE KEY UPDATE
-- The "upsert" pattern: insert if new, update if already exists
-- =============================================================

-- If the product_id already exists in vip_customers, update total_spent instead
INSERT INTO vip_customers (customer_id, full_name, total_spent)
VALUES (1, 'Amara Osei', 999999.00)
ON DUPLICATE KEY UPDATE
    total_spent = VALUES(total_spent);

-- =============================================================
-- 3. UPDATE — Modify existing rows
-- =============================================================

-- Update a single row by primary key (always use WHERE!)
UPDATE products
SET price = 860000.00
WHERE product_id = 1;

-- Update multiple columns at once
UPDATE customers
SET city = 'Lagos', state = 'Lagos'
WHERE customer_id = 5;

-- Update using a calculation
UPDATE products
SET price = price * 1.10   -- increase all prices by 10%
WHERE category_id = 2;     -- only phones

-- Update based on data in another table (correlated update)
UPDATE products p
JOIN (
    SELECT product_id, AVG(rating) AS avg_rating
    FROM reviews
    GROUP BY product_id
) r ON p.product_id = r.product_id
SET p.stock_qty = p.stock_qty - 5   -- reduce stock for reviewed products
WHERE r.avg_rating < 3;             -- only poorly rated ones

-- =============================================================
-- 4. DELETE — Remove rows
-- =============================================================

-- Delete a specific row
DELETE FROM reviews
WHERE review_id = 6;

-- Delete with a condition
DELETE FROM orders
WHERE status = 'cancelled'
AND order_date < '2024-01-01';

-- Delete using a subquery (delete customers who never ordered)
DELETE FROM customers
WHERE customer_id NOT IN (
    SELECT DISTINCT customer_id FROM orders
);
-- Note: MySQL sometimes needs a workaround for this pattern:
-- DELETE FROM customers WHERE customer_id NOT IN (
--     SELECT customer_id FROM (SELECT DISTINCT customer_id FROM orders) AS sub
-- );

-- =============================================================
-- 5. REPLACE — Insert or completely overwrite a row
-- =============================================================

-- REPLACE deletes the old row and inserts a new one if PK/UNIQUE conflicts.
-- Different from ON DUPLICATE KEY UPDATE — all columns are replaced.
-- Useful when you want a clean overwrite, not a partial update.

REPLACE INTO vip_customers (customer_id, full_name, total_spent)
VALUES (1, 'Amara Osei', 1200000.00);

-- =============================================================
-- Cleanup
-- =============================================================
DROP TABLE IF EXISTS vip_customers;
