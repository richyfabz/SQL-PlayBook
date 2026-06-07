-- =============================================================
-- FILE: 13_optimization/optimization.sql
-- CONCEPT: Query Optimization & Performance
-- Topics: EXPLAIN, query rewrites, anti-patterns, schema tips
-- =============================================================

USE shopdb;

-- =============================================================
-- 1. EXPLAIN ANALYZE — See actual vs estimated execution
--    (MySQL 8.0.18+ supports EXPLAIN ANALYZE)
-- =============================================================

EXPLAIN ANALYZE
SELECT c.full_name, COUNT(o.order_id) AS orders
FROM customers c
LEFT JOIN orders o ON c.customer_id = o.customer_id
GROUP BY c.customer_id, c.full_name;
/*
Read output:
  -> Table scan on customers (cost=... rows=10) (actual time=... rows=10)
  -> Index lookup on orders (cost=... rows=...) (actual time=...)
  actual rows vs estimated rows: big differences mean stale statistics
  Run ANALYZE TABLE orders; to update stats
*/

-- =============================================================
-- 2. Anti-Pattern: SELECT * — Always name columns
-- =============================================================

-- BAD: fetches all columns including unused ones, breaks on schema change
-- SELECT * FROM orders JOIN customers ON ...;

-- GOOD: only what you need
SELECT o.order_id, o.status, c.full_name, c.city
FROM orders o
JOIN customers c ON o.customer_id = c.customer_id;

-- =============================================================
-- 3. Anti-Pattern: Function on indexed column in WHERE
--    Functions destroy index usage
-- =============================================================

-- BAD: YEAR() wraps the column — index on order_date can't be used
EXPLAIN SELECT * FROM orders WHERE YEAR(order_date) = 2024;
-- type = ALL → full table scan

-- GOOD: use a range on the column itself
EXPLAIN SELECT * FROM orders
WHERE order_date >= '2024-01-01' AND order_date < '2025-01-01';
-- type = range → uses idx_orders_date

-- =============================================================
-- 4. Anti-Pattern: OR across columns — Use UNION instead
-- =============================================================

-- BAD: OR across different columns often can't use indexes well
EXPLAIN
SELECT * FROM customers
WHERE city = 'Lagos' OR state = 'FCT';

-- GOOD: UNION allows each part to use its own index
EXPLAIN
SELECT * FROM customers WHERE city = 'Lagos'
UNION
SELECT * FROM customers WHERE state = 'FCT';

-- =============================================================
-- 5. Anti-Pattern: Correlated subquery in SELECT — Use JOIN
-- =============================================================

-- BAD: runs a subquery for every row (N queries)
SELECT
    order_id,
    (SELECT full_name FROM customers WHERE customer_id = o.customer_id) AS name
FROM orders o;

-- GOOD: one JOIN instead
SELECT o.order_id, c.full_name
FROM orders o
JOIN customers c ON o.customer_id = c.customer_id;

-- =============================================================
-- 6. Anti-Pattern: LIKE with leading wildcard
-- =============================================================

-- BAD: leading % means MySQL can't use an index (must scan every row)
EXPLAIN SELECT * FROM products WHERE name LIKE '%phone%';

-- GOOD options:
-- Option A: trailing wildcard only (can use index)
EXPLAIN SELECT * FROM products WHERE name LIKE 'iPhone%';

-- Option B: full-text index (see 10_indexes)
-- SELECT * FROM products WHERE MATCH(name) AGAINST ('phone' IN BOOLEAN MODE);

-- =============================================================
-- 7. Pagination: OFFSET gets slower at scale — use keyset instead
-- =============================================================

-- BAD (slow at large offsets): MySQL reads and discards 10,000 rows
-- SELECT * FROM orders ORDER BY order_id LIMIT 20 OFFSET 10000;

-- GOOD: Keyset pagination — continue from last seen ID
-- First page:
SELECT order_id, customer_id, order_date, status
FROM orders
ORDER BY order_id ASC
LIMIT 20;

-- Next page (pass last order_id from previous page, e.g. 7):
SELECT order_id, customer_id, order_date, status
FROM orders
WHERE order_id > 7            -- keyset: start after last seen
ORDER BY order_id ASC
LIMIT 20;

-- =============================================================
-- 8. COUNT(*) vs COUNT(1) vs COUNT(column)
-- =============================================================

-- COUNT(*) and COUNT(1) are equivalent — use COUNT(*)
-- COUNT(column) skips NULLs — use intentionally

-- Count all orders
SELECT COUNT(*) FROM orders;

-- Count only paid orders (NULLs from LEFT JOIN are excluded)
SELECT COUNT(p.payment_id) AS paid_orders
FROM orders o
LEFT JOIN payments p ON o.order_id = p.order_id;

-- =============================================================
-- 9. Use LIMIT on exploratory queries
-- =============================================================

-- Always LIMIT when exploring unfamiliar tables
SELECT * FROM orders LIMIT 10;
SELECT * FROM order_items LIMIT 10;

-- =============================================================
-- 10. ANALYZE TABLE — Update optimizer statistics
-- =============================================================

-- If EXPLAIN shows row estimates far off from actual:
ANALYZE TABLE orders;
ANALYZE TABLE order_items;
ANALYZE TABLE customers;
-- Then re-run EXPLAIN — estimates should now be accurate

-- =============================================================
-- 11. Query rewrite: EXISTS vs IN for large subqueries
-- =============================================================

-- For large outer sets, EXISTS is faster than IN
-- IN materializes the full subquery; EXISTS stops at first match

-- Less efficient at scale:
SELECT full_name FROM customers
WHERE customer_id IN (SELECT customer_id FROM orders WHERE status = 'delivered');

-- More efficient at scale:
SELECT full_name FROM customers c
WHERE EXISTS (
    SELECT 1 FROM orders o
    WHERE o.customer_id = c.customer_id AND o.status = 'delivered'
);

-- =============================================================
-- 12. Summary Table — Pre-aggregate for dashboards
-- =============================================================

-- If a dashboard query is slow because it aggregates millions of rows:
-- Create a summary table and refresh it nightly

CREATE TABLE IF NOT EXISTS daily_revenue_summary (
    summary_date  DATE            NOT NULL,
    total_orders  INT             NOT NULL DEFAULT 0,
    total_revenue DECIMAL(14,2)   NOT NULL DEFAULT 0,
    PRIMARY KEY (summary_date)
);

-- Populate via INSERT ... SELECT
INSERT INTO daily_revenue_summary (summary_date, total_orders, total_revenue)
SELECT
    DATE(o.order_date),
    COUNT(DISTINCT o.order_id),
    COALESCE(SUM(p.amount), 0)
FROM orders o
LEFT JOIN payments p ON o.order_id = p.order_id
GROUP BY DATE(o.order_date)
ON DUPLICATE KEY UPDATE
    total_orders  = VALUES(total_orders),
    total_revenue = VALUES(total_revenue);

-- Dashboard query is now instant (no joins, no aggregation)
SELECT * FROM daily_revenue_summary ORDER BY summary_date DESC;

DROP TABLE IF EXISTS daily_revenue_summary;
