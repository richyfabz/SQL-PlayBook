-- =============================================================
-- FILE: 05_aggregations/aggregations.sql
-- CONCEPT: Aggregations & Grouping
-- Keywords: COUNT, SUM, AVG, MIN, MAX, GROUP BY, HAVING, ROLLUP
-- =============================================================

USE shopdb;

-- =============================================================
-- 1. Basic Aggregate Functions
-- =============================================================

-- Total number of customers
SELECT COUNT(*) AS total_customers FROM customers;

-- Only active customers
SELECT COUNT(*) AS active_customers FROM customers WHERE is_active = 1;

-- COUNT(column) ignores NULLs — COUNT(*) counts all rows
SELECT
    COUNT(*)              AS total_orders,
    COUNT(payment_id)     AS paid_orders       -- NULLs excluded
FROM orders o
LEFT JOIN payments p ON o.order_id = p.order_id;

-- Revenue metrics
SELECT
    SUM(amount)           AS total_revenue,
    AVG(amount)           AS avg_order_value,
    MIN(amount)           AS smallest_order,
    MAX(amount)           AS largest_order
FROM payments;

-- =============================================================
-- 2. GROUP BY — Aggregate per group
-- =============================================================

-- Orders per customer
SELECT
    customer_id,
    COUNT(*)              AS order_count
FROM orders
GROUP BY customer_id
ORDER BY order_count DESC;

-- Revenue per payment method
SELECT
    method,
    COUNT(*)              AS transactions,
    SUM(amount)           AS total_revenue,
    ROUND(AVG(amount), 2) AS avg_transaction
FROM payments
GROUP BY method;

-- Orders per month in 2024
SELECT
    YEAR(order_date)      AS year,
    MONTH(order_date)     AS month,
    COUNT(*)              AS orders_placed
FROM orders
WHERE YEAR(order_date) = 2024
GROUP BY YEAR(order_date), MONTH(order_date)
ORDER BY month;

-- Revenue per product (join needed)
SELECT
    p.name                AS product,
    SUM(oi.quantity)      AS units_sold,
    SUM(oi.quantity * oi.unit_price) AS revenue
FROM order_items oi
JOIN products p ON oi.product_id = p.product_id
GROUP BY p.product_id, p.name
ORDER BY revenue DESC;

-- =============================================================
-- 3. HAVING — Filter on aggregate results (not WHERE)
-- =============================================================

-- Customers who placed more than 1 order
SELECT
    customer_id,
    COUNT(*) AS order_count
FROM orders
GROUP BY customer_id
HAVING order_count > 1;

-- Products with average rating below 4
SELECT
    p.name,
    COUNT(r.review_id)    AS review_count,
    ROUND(AVG(r.rating), 2) AS avg_rating
FROM products p
LEFT JOIN reviews r ON p.product_id = r.product_id
GROUP BY p.product_id, p.name
HAVING avg_rating < 4 OR avg_rating IS NULL
ORDER BY avg_rating ASC;

-- Payment methods with total revenue over ₦500,000
SELECT
    method,
    SUM(amount) AS total
FROM payments
GROUP BY method
HAVING total > 500000;

-- =============================================================
-- 4. GROUP BY + HAVING together with JOINs
-- =============================================================

-- High-value customers: total spend over ₦500,000
SELECT
    c.full_name,
    c.city,
    COUNT(DISTINCT o.order_id)          AS orders,
    SUM(oi.quantity * oi.unit_price)    AS lifetime_value
FROM customers c
JOIN orders o      ON c.customer_id = o.customer_id
JOIN order_items oi ON o.order_id   = oi.order_id
GROUP BY c.customer_id, c.full_name, c.city
HAVING lifetime_value >= 500000
ORDER BY lifetime_value DESC;

-- =============================================================
-- 5. GROUP BY WITH ROLLUP — Subtotals and grand total
-- =============================================================

-- Revenue by state with subtotals and a grand total row
SELECT
    COALESCE(c.state, 'GRAND TOTAL') AS state,
    COUNT(DISTINCT o.order_id)        AS orders,
    SUM(p.amount)                     AS revenue
FROM orders o
JOIN customers c ON o.customer_id = c.customer_id
JOIN payments p  ON o.order_id    = p.order_id
GROUP BY c.state WITH ROLLUP;

-- =============================================================
-- 6. Filtering before vs after grouping
-- =============================================================

-- WHERE runs before GROUP BY (filter raw rows first)
-- HAVING runs after GROUP BY (filter grouped results)

-- "Delivered orders per city, only for Lagos customers, with more than 1 order"
SELECT
    c.city,
    COUNT(*) AS delivered_orders
FROM orders o
JOIN customers c ON o.customer_id = c.customer_id
WHERE o.status = 'delivered'           -- filters rows BEFORE grouping
  AND c.city = 'Lagos'
GROUP BY c.city
HAVING delivered_orders > 1;           -- filters groups AFTER grouping
