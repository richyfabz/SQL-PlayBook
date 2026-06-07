-- =============================================================
-- FILE: 10_indexes/indexes.sql
-- CONCEPT: Indexes — Speed up queries, understand EXPLAIN
-- Types: Single-column, composite, unique, full-text
-- Tools: EXPLAIN, EXPLAIN ANALYZE
-- =============================================================

USE shopdb;

-- =============================================================
-- 1. Why indexes exist — See the problem first
-- =============================================================

-- Without an index, MySQL scans every row (full table scan)
-- Run EXPLAIN to see what MySQL will do BEFORE executing
EXPLAIN SELECT * FROM orders WHERE status = 'delivered';
-- Look for: type = 'ALL' → full table scan (bad on large tables)

-- =============================================================
-- 2. CREATE INDEX — Single column
-- =============================================================

-- Index on orders.status (used in WHERE status = '...')
CREATE INDEX idx_orders_status ON orders(status);

-- Index on orders.order_date (used for date range queries)
CREATE INDEX idx_orders_date ON orders(order_date);

-- Index on customers.city
CREATE INDEX idx_customers_city ON customers(city);

-- Index on products.category_id (used in joins)
CREATE INDEX idx_products_category ON products(category_id);

-- =============================================================
-- 3. EXPLAIN again — See the improvement
-- =============================================================

EXPLAIN SELECT * FROM orders WHERE status = 'delivered';
-- Now: type = 'ref' or 'range' → index is used (much faster)

EXPLAIN SELECT * FROM orders WHERE order_date BETWEEN '2024-01-01' AND '2024-03-31';
-- type = 'range' → uses idx_orders_date

-- =============================================================
-- 4. UNIQUE INDEX — Enforces uniqueness AND speeds up lookups
-- =============================================================

-- Already have UNIQUE on customers.email from table definition
-- But you can also add it explicitly:
-- CREATE UNIQUE INDEX uq_customers_email ON customers(email);

-- Unique index on reviews: one review per customer per product
CREATE UNIQUE INDEX uq_review_customer_product
    ON reviews(customer_id, product_id);

-- =============================================================
-- 5. COMPOSITE INDEX — Index on multiple columns
--    Column order matters: leftmost prefix rule
-- =============================================================

-- Queries that filter on (status, order_date) benefit from:
CREATE INDEX idx_orders_status_date ON orders(status, order_date);

-- This index helps:
--   WHERE status = 'delivered'                        ✅ (leftmost column)
--   WHERE status = 'delivered' AND order_date > ...   ✅ (both columns)
-- This index does NOT help:
--   WHERE order_date > '2024-01-01'                   ❌ (skips leftmost column)

-- Demonstrate composite index usage
EXPLAIN
SELECT * FROM orders
WHERE status = 'delivered' AND order_date >= '2024-01-01';

-- =============================================================
-- 6. FULL-TEXT INDEX — For text search (LIKE '%...' is slow)
-- =============================================================

-- Add full-text index on products.name
ALTER TABLE products ADD FULLTEXT idx_products_name_ft (name);

-- Use MATCH...AGAINST instead of LIKE for full-text search
SELECT name, price
FROM products
WHERE MATCH(name) AGAINST ('wireless bluetooth' IN BOOLEAN MODE);

-- LIKE with leading wildcard can't use a normal index:
EXPLAIN SELECT * FROM products WHERE name LIKE '%wireless%';
-- type = 'ALL' → full scan

-- Full-text is much faster at scale for search features

-- =============================================================
-- 7. EXPLAIN columns to understand
-- =============================================================

-- Run and read this output carefully
EXPLAIN
SELECT
    c.full_name,
    o.order_id,
    o.status
FROM orders o
JOIN customers c ON o.customer_id = c.customer_id
WHERE o.status = 'delivered'
  AND c.city = 'Lagos';

/*
Key EXPLAIN columns:
  type:
    ALL     → full table scan (worst, avoid on large tables)
    index   → full index scan (ok)
    range   → index range scan (good)
    ref     → index lookup by exact value (good)
    eq_ref  → unique index lookup (best for joins)
    const   → single-row lookup via primary key (best)

  key         → which index MySQL actually used (NULL = no index)
  rows        → estimated rows MySQL must examine (lower = faster)
  Extra:
    'Using index'          → covering index (data served from index alone)
    'Using where'          → filter applied after index lookup
    'Using filesort'       → sort done in memory (consider index on ORDER BY col)
    'Using temporary'      → temp table (expensive, look to optimize)
*/

-- =============================================================
-- 8. Covering Index — Index contains all needed columns
--    Query never touches the actual table rows (fastest possible)
-- =============================================================

-- Query only needs product_id and unit_price from order_items
CREATE INDEX idx_orderitems_covering ON order_items(order_id, product_id, unit_price);

EXPLAIN
SELECT product_id, unit_price
FROM order_items
WHERE order_id = 1;
-- Extra: 'Using index' → covered entirely by index, never reads table rows

-- =============================================================
-- 9. Show and drop indexes
-- =============================================================

-- See all indexes on a table
SHOW INDEX FROM orders;
SHOW INDEX FROM products;

-- Drop an index when it's no longer needed
DROP INDEX idx_customers_city ON customers;
