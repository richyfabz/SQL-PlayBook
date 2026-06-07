-- =============================================================
-- FILE: 04_joins/joins.sql
-- CONCEPT: All JOIN types
-- Types: INNER, LEFT, RIGHT, FULL (simulated), CROSS, SELF
-- =============================================================

USE shopdb;

-- =============================================================
-- 1. INNER JOIN — Only rows that match in BOTH tables
-- =============================================================

-- Get all orders with customer names (only customers who ordered)
SELECT
    o.order_id,
    c.full_name,
    c.city,
    o.order_date,
    o.status
FROM orders o
INNER JOIN customers c ON o.customer_id = c.customer_id;

-- Three-table join: order + customer + payment
SELECT
    o.order_id,
    c.full_name        AS customer,
    o.status,
    p.amount           AS amount_paid,
    p.method
FROM orders o
JOIN customers c  ON o.customer_id = c.customer_id
JOIN payments p   ON o.order_id    = p.order_id;   -- only orders that have payments

-- =============================================================
-- 2. LEFT JOIN — All rows from left table, matched rows from right
--    NULL fills where there's no match on the right
-- =============================================================

-- All customers, even those who never ordered
SELECT
    c.customer_id,
    c.full_name,
    o.order_id,        -- NULL if never ordered
    o.status
FROM customers c
LEFT JOIN orders o ON c.customer_id = o.customer_id;

-- Find customers who have NEVER placed an order (NULL trick)
SELECT
    c.customer_id,
    c.full_name
FROM customers c
LEFT JOIN orders o ON c.customer_id = o.customer_id
WHERE o.order_id IS NULL;

-- All orders with payment info — show even unpaid orders
SELECT
    o.order_id,
    o.status,
    p.amount,          -- NULL if no payment recorded
    p.method
FROM orders o
LEFT JOIN payments p ON o.order_id = p.order_id;

-- =============================================================
-- 3. RIGHT JOIN — All rows from right table, matched from left
--    (Less common — usually rewrite as LEFT JOIN by swapping tables)
-- =============================================================

-- All products, even those with no order items
SELECT
    p.product_id,
    p.name,
    oi.order_id        -- NULL if product was never ordered
FROM order_items oi
RIGHT JOIN products p ON oi.product_id = p.product_id;

-- =============================================================
-- 4. FULL OUTER JOIN (simulated in MySQL with UNION)
--    MySQL doesn't support FULL OUTER JOIN natively
-- =============================================================

-- All customers and all orders — matched where possible, NULL elsewhere
SELECT
    c.customer_id,
    c.full_name,
    o.order_id,
    o.status
FROM customers c
LEFT JOIN orders o ON c.customer_id = o.customer_id

UNION

SELECT
    c.customer_id,
    c.full_name,
    o.order_id,
    o.status
FROM customers c
RIGHT JOIN orders o ON c.customer_id = o.customer_id;

-- =============================================================
-- 5. CROSS JOIN — Every row from left × every row from right
--    (Cartesian product — use intentionally)
-- =============================================================

-- Generate all possible customer-product combinations (e.g. for recommendation seeding)
SELECT
    c.full_name,
    p.name AS product_name
FROM customers c
CROSS JOIN products p
WHERE c.is_active = 1
LIMIT 20;   -- limit because this grows fast: 10 customers × 10 products = 100 rows

-- =============================================================
-- 6. SELF JOIN — Join a table to itself
--    Used for hierarchical/relational data in the same table
-- =============================================================

-- categories table has a parent_id that references its own category_id
-- This lets us find sub-categories and their parents
SELECT
    child.name         AS subcategory,
    parent.name        AS parent_category
FROM categories child
JOIN categories parent ON child.parent_id = parent.category_id;

-- =============================================================
-- 7. Practical multi-table report: Full order detail
-- =============================================================

-- Line-item level order report joining 5 tables
SELECT
    o.order_id,
    c.full_name                                  AS customer,
    c.city,
    p.name                                       AS product,
    cat.name                                     AS category,
    oi.quantity,
    oi.unit_price,
    oi.quantity * oi.unit_price                  AS line_total,
    o.status,
    pay.method                                   AS payment_method
FROM orders o
JOIN customers c    ON o.customer_id    = c.customer_id
JOIN order_items oi ON o.order_id       = oi.order_id
JOIN products p     ON oi.product_id    = p.product_id
JOIN categories cat ON p.category_id    = cat.category_id
LEFT JOIN payments pay ON o.order_id   = pay.order_id
ORDER BY o.order_id, oi.item_id;
