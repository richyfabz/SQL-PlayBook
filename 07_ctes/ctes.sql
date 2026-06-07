-- =============================================================
-- FILE: 07_ctes/ctes.sql
-- CONCEPT: Common Table Expressions (CTEs)
-- Keywords: WITH, Recursive CTEs
-- =============================================================

USE shopdb;

-- =============================================================
-- 1. Basic CTE — Named temporary result set
-- =============================================================

-- Customer lifetime value (cleaner than inline view)
WITH customer_ltv AS (
    SELECT
        c.customer_id,
        c.full_name,
        c.city,
        COUNT(DISTINCT o.order_id)          AS total_orders,
        SUM(oi.quantity * oi.unit_price)    AS lifetime_value
    FROM customers c
    JOIN orders o       ON c.customer_id = o.customer_id
    JOIN order_items oi ON o.order_id    = oi.order_id
    GROUP BY c.customer_id, c.full_name, c.city
)
SELECT * FROM customer_ltv
WHERE lifetime_value > 500000
ORDER BY lifetime_value DESC;

-- =============================================================
-- 2. Multiple CTEs — Chain them, reference earlier ones
-- =============================================================

WITH
-- Step 1: revenue per product
product_revenue AS (
    SELECT
        p.product_id,
        p.name,
        p.category_id,
        SUM(oi.quantity * oi.unit_price) AS revenue
    FROM products p
    JOIN order_items oi ON p.product_id = oi.product_id
    GROUP BY p.product_id, p.name, p.category_id
),

-- Step 2: revenue per category (references CTE above)
category_revenue AS (
    SELECT
        cat.name                AS category,
        SUM(pr.revenue)         AS total_revenue,
        COUNT(pr.product_id)    AS products_sold
    FROM product_revenue pr
    JOIN categories cat ON pr.category_id = cat.category_id
    GROUP BY cat.category_id, cat.name
)

-- Final query: categories above ₦500k revenue
SELECT * FROM category_revenue
WHERE total_revenue > 500000
ORDER BY total_revenue DESC;

-- =============================================================
-- 3. CTE for deduplication / complex filtering
-- =============================================================

-- Find customers whose most recent order was NOT delivered
WITH latest_orders AS (
    SELECT
        customer_id,
        MAX(order_date) AS last_order_date
    FROM orders
    GROUP BY customer_id
),
latest_order_status AS (
    SELECT
        o.customer_id,
        o.status,
        o.order_date
    FROM orders o
    JOIN latest_orders lo
      ON o.customer_id = lo.customer_id
     AND o.order_date  = lo.last_order_date
)
SELECT
    c.full_name,
    los.status        AS last_order_status,
    los.order_date    AS last_order_date
FROM customers c
JOIN latest_order_status los ON c.customer_id = los.customer_id
WHERE los.status != 'delivered'
ORDER BY los.order_date DESC;

-- =============================================================
-- 4. Recursive CTE — Walk a hierarchy
--    The only way to traverse self-referencing tables in SQL
-- =============================================================

-- Traverse category hierarchy: top-level → sub-categories
-- categories.parent_id references categories.category_id

WITH RECURSIVE category_tree AS (

    -- Anchor: start with top-level categories (no parent)
    SELECT
        category_id,
        name,
        parent_id,
        0               AS depth,
        name            AS path
    FROM categories
    WHERE parent_id IS NULL

    UNION ALL

    -- Recursive: join children to already-found parents
    SELECT
        c.category_id,
        c.name,
        c.parent_id,
        ct.depth + 1,
        CONCAT(ct.path, ' > ', c.name)  AS path
    FROM categories c
    JOIN category_tree ct ON c.parent_id = ct.category_id
)

SELECT
    depth,
    path,
    category_id
FROM category_tree
ORDER BY path;

-- =============================================================
-- 5. CTE used in UPDATE / DELETE (MySQL 8.0+)
-- =============================================================

-- Mark as inactive any customer who hasn't ordered in 2024
WITH inactive_customers AS (
    SELECT customer_id
    FROM customers
    WHERE customer_id NOT IN (
        SELECT DISTINCT customer_id
        FROM orders
        WHERE YEAR(order_date) = 2024
    )
)
UPDATE customers
SET is_active = 0
WHERE customer_id IN (SELECT customer_id FROM inactive_customers);

-- Reset for demo
UPDATE customers SET is_active = 1 WHERE customer_id IN (1,2,3,5,6,7,9,10);
