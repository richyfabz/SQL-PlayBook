-- =============================================================
-- FILE: 06_subqueries/subqueries.sql
-- CONCEPT: Subqueries
-- Types: Scalar, Column, Table (inline view), Correlated, EXISTS
-- =============================================================

USE shopdb;

-- =============================================================
-- 1. Scalar Subquery — Returns a single value, used inline
-- =============================================================

-- Products priced above the average product price
SELECT name, price
FROM products
WHERE price > (SELECT AVG(price) FROM products)
ORDER BY price DESC;

-- How much above/below average is each product?
SELECT
    name,
    price,
    ROUND(price - (SELECT AVG(price) FROM products), 2) AS diff_from_avg
FROM products
ORDER BY diff_from_avg DESC;

-- =============================================================
-- 2. Column Subquery — Returns a list of values (used with IN/NOT IN)
-- =============================================================

-- Customers who have placed at least one order
SELECT full_name, email
FROM customers
WHERE customer_id IN (
    SELECT DISTINCT customer_id FROM orders
);

-- Customers who have NEVER ordered (NOT IN)
SELECT full_name, email
FROM customers
WHERE customer_id NOT IN (
    SELECT DISTINCT customer_id FROM orders
);

-- Products that appear in at least one order
SELECT name, price
FROM products
WHERE product_id IN (
    SELECT DISTINCT product_id FROM order_items
);

-- =============================================================
-- 3. Inline View / Derived Table — Subquery in FROM clause
--    Treat the result of a query as a temporary table
-- =============================================================

-- Average order value per customer, then filter for high-value ones
SELECT
    customer_id,
    full_name,
    avg_spent
FROM (
    SELECT
        c.customer_id,
        c.full_name,
        AVG(p.amount) AS avg_spent
    FROM customers c
    JOIN orders o    ON c.customer_id = o.customer_id
    JOIN payments p  ON o.order_id    = p.order_id
    GROUP BY c.customer_id, c.full_name
) AS customer_avg
WHERE avg_spent > 500000;

-- Top 3 revenue-generating categories
SELECT category_name, total_revenue
FROM (
    SELECT
        cat.name                             AS category_name,
        SUM(oi.quantity * oi.unit_price)     AS total_revenue
    FROM order_items oi
    JOIN products p  ON oi.product_id  = p.product_id
    JOIN categories cat ON p.category_id = cat.category_id
    GROUP BY cat.category_id, cat.name
) AS cat_revenue
ORDER BY total_revenue DESC
LIMIT 3;

-- =============================================================
-- 4. Correlated Subquery — References outer query's row
--    Re-runs for every row in the outer query
-- =============================================================

-- For each product, show whether its price is above its category's average
SELECT
    p.name,
    p.price,
    (
        SELECT ROUND(AVG(p2.price), 2)
        FROM products p2
        WHERE p2.category_id = p.category_id  -- references outer row
    ) AS category_avg,
    CASE
        WHEN p.price > (
            SELECT AVG(p2.price) FROM products p2
            WHERE p2.category_id = p.category_id
        )
        THEN 'Above Avg'
        ELSE 'Below Avg'
    END AS vs_category
FROM products p
ORDER BY p.category_id, p.price DESC;

-- Customers whose last order status was 'delivered'
SELECT full_name
FROM customers c
WHERE (
    SELECT status
    FROM orders o
    WHERE o.customer_id = c.customer_id
    ORDER BY order_date DESC
    LIMIT 1
) = 'delivered';

-- =============================================================
-- 5. EXISTS / NOT EXISTS — Check if a related row exists
--    More efficient than IN for large datasets
-- =============================================================

-- Customers who have at least one delivered order
SELECT full_name, city
FROM customers c
WHERE EXISTS (
    SELECT 1
    FROM orders o
    WHERE o.customer_id = c.customer_id
    AND o.status = 'delivered'
);

-- Products that have no reviews (NOT EXISTS)
SELECT name, price
FROM products p
WHERE NOT EXISTS (
    SELECT 1
    FROM reviews r
    WHERE r.product_id = p.product_id
);

-- =============================================================
-- 6. Subquery in SELECT clause (computed column per row)
-- =============================================================

-- For each order, show total items in that order
SELECT
    o.order_id,
    o.status,
    (
        SELECT COUNT(*)
        FROM order_items oi
        WHERE oi.order_id = o.order_id
    ) AS item_count,
    (
        SELECT SUM(oi2.quantity * oi2.unit_price)
        FROM order_items oi2
        WHERE oi2.order_id = o.order_id
    ) AS order_total
FROM orders o;
