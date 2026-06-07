-- =============================================================
-- FILE: 09_views/views.sql
-- CONCEPT: Views — Stored queries as virtual tables
-- Types: Simple views, complex views, updatable views
-- =============================================================

USE shopdb;

-- =============================================================
-- 1. Simple View — Reusable query saved as a virtual table
-- =============================================================

-- A clean order summary without exposing raw tables to app/BI tool
CREATE OR REPLACE VIEW v_order_summary AS
SELECT
    o.order_id,
    c.full_name         AS customer_name,
    c.city,
    c.state,
    o.order_date,
    o.status,
    COUNT(oi.item_id)   AS item_count,
    SUM(oi.quantity * oi.unit_price) AS order_total
FROM orders o
JOIN customers c    ON o.customer_id = o.customer_id
JOIN order_items oi ON o.order_id    = oi.order_id
GROUP BY o.order_id, c.full_name, c.city, c.state, o.order_date, o.status;

-- Use it just like a table
SELECT * FROM v_order_summary WHERE status = 'delivered';
SELECT * FROM v_order_summary WHERE city = 'Lagos' ORDER BY order_total DESC;

-- =============================================================
-- 2. Revenue Analytics View — Complex, multi-join
-- =============================================================

CREATE OR REPLACE VIEW v_product_performance AS
SELECT
    p.product_id,
    p.name                              AS product_name,
    cat.name                            AS category,
    p.price                             AS current_price,
    p.stock_qty,
    COALESCE(SUM(oi.quantity), 0)       AS units_sold,
    COALESCE(SUM(oi.quantity * oi.unit_price), 0) AS total_revenue,
    COALESCE(AVG(r.rating), 0)          AS avg_rating,
    COUNT(DISTINCT r.review_id)         AS review_count
FROM products p
LEFT JOIN categories cat ON p.category_id   = cat.category_id
LEFT JOIN order_items oi ON p.product_id    = oi.product_id
LEFT JOIN reviews r      ON p.product_id    = r.product_id
GROUP BY p.product_id, p.name, cat.name, p.price, p.stock_qty;

-- Query it like a table
SELECT product_name, total_revenue, avg_rating
FROM v_product_performance
WHERE total_revenue > 0
ORDER BY total_revenue DESC;

-- =============================================================
-- 3. Customer Lifetime Value View
-- =============================================================

CREATE OR REPLACE VIEW v_customer_ltv AS
SELECT
    c.customer_id,
    c.full_name,
    c.city,
    c.state,
    c.signup_date,
    c.is_active,
    COUNT(DISTINCT o.order_id)              AS total_orders,
    COALESCE(SUM(oi.quantity * oi.unit_price), 0) AS lifetime_value,
    COALESCE(MAX(o.order_date), NULL)       AS last_order_date,
    DATEDIFF(CURDATE(), c.signup_date)      AS days_since_signup
FROM customers c
LEFT JOIN orders o       ON c.customer_id = o.customer_id
LEFT JOIN order_items oi ON o.order_id    = oi.order_id
GROUP BY c.customer_id, c.full_name, c.city, c.state, c.signup_date, c.is_active;

SELECT * FROM v_customer_ltv ORDER BY lifetime_value DESC;

-- =============================================================
-- 4. Simple updatable view
--    A view on one table with no GROUP BY, no aggregates, no joins
--    MySQL allows INSERT/UPDATE through it
-- =============================================================

CREATE OR REPLACE VIEW v_active_customers AS
SELECT customer_id, full_name, email, city, state
FROM customers
WHERE is_active = 1;

-- Read from it
SELECT * FROM v_active_customers;

-- Update through it (only columns in the view can be changed)
UPDATE v_active_customers
SET city = 'Lagos'
WHERE customer_id = 5;

-- =============================================================
-- 5. View with CHECK OPTION — Prevents data outside view's scope
-- =============================================================

CREATE OR REPLACE VIEW v_lagos_customers AS
SELECT customer_id, full_name, email, city, state, is_active
FROM customers
WHERE city = 'Lagos'
WITH CHECK OPTION;   -- prevents inserting/updating rows that would be invisible to this view

-- This would fail (city = 'Abuja' is outside the view's WHERE):
-- INSERT INTO v_lagos_customers (full_name, email, city, state, signup_date)
-- VALUES ('Test', 'test@email.com', 'Abuja', 'FCT', CURDATE());

-- =============================================================
-- 6. List, inspect, and drop views
-- =============================================================

-- See all views in database
SHOW FULL TABLES WHERE Table_type = 'VIEW';

-- See the definition of a view
SHOW CREATE VIEW v_order_summary\G

-- Drop a view
DROP VIEW IF EXISTS v_active_customers;
DROP VIEW IF EXISTS v_lagos_customers;
