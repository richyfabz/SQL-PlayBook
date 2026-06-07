-- =============================================================
-- FILE: 01_ddl/ddl.sql
-- CONCEPT: Data Definition Language (DDL)
-- Commands: CREATE, ALTER, DROP, TRUNCATE, RENAME
-- =============================================================

USE shopdb;

-- =============================================================
-- 1. CREATE TABLE — Define a new table with columns and types
-- =============================================================

-- Basic table creation with constraints
CREATE TABLE IF NOT EXISTS wishlists (
    wishlist_id   INT           AUTO_INCREMENT PRIMARY KEY,
    customer_id   INT           NOT NULL,
    product_id    INT           NOT NULL,
    added_at      DATETIME      DEFAULT CURRENT_TIMESTAMP,

    -- Composite unique constraint: a customer can't add same product twice
    UNIQUE KEY uq_customer_product (customer_id, product_id),

    FOREIGN KEY (customer_id) REFERENCES customers(customer_id) ON DELETE CASCADE,
    FOREIGN KEY (product_id)  REFERENCES products(product_id)   ON DELETE CASCADE
);

-- =============================================================
-- 2. ALTER TABLE — Modify an existing table
-- =============================================================

-- ADD a column
ALTER TABLE customers
    ADD COLUMN phone VARCHAR(20) AFTER email;

-- ADD multiple columns at once
ALTER TABLE products
    ADD COLUMN weight_kg  DECIMAL(6,2) DEFAULT NULL,
    ADD COLUMN is_active  TINYINT(1)   DEFAULT 1;

-- MODIFY a column's type or constraints
ALTER TABLE customers
    MODIFY COLUMN phone VARCHAR(15) NOT NULL DEFAULT 'N/A';

-- RENAME a column (MySQL 8.0+)
ALTER TABLE customers
    RENAME COLUMN phone TO phone_number;

-- ADD an index via ALTER
ALTER TABLE orders
    ADD INDEX idx_order_date (order_date);

-- DROP a column
ALTER TABLE customers
    DROP COLUMN phone_number;

-- =============================================================
-- 3. DROP TABLE — Permanently remove a table
-- =============================================================

-- Safe drop — won't error if table doesn't exist
DROP TABLE IF EXISTS wishlists;

-- =============================================================
-- 4. TRUNCATE — Remove all rows, keep the table structure
-- =============================================================

-- Create a temp log table to safely demo TRUNCATE
CREATE TABLE IF NOT EXISTS temp_logs (
    log_id    INT AUTO_INCREMENT PRIMARY KEY,
    message   VARCHAR(200),
    logged_at DATETIME DEFAULT CURRENT_TIMESTAMP
);

INSERT INTO temp_logs (message) VALUES ('Log entry 1'), ('Log entry 2');

-- TRUNCATE is faster than DELETE with no WHERE — resets AUTO_INCREMENT too
TRUNCATE TABLE temp_logs;

DROP TABLE IF EXISTS temp_logs;

-- =============================================================
-- 5. RENAME TABLE
-- =============================================================

-- Rename a table (useful during refactors)
-- RENAME TABLE old_name TO new_name;
-- Example (commented so it doesn't break other scripts):
-- RENAME TABLE reviews TO product_reviews;
-- RENAME TABLE product_reviews TO reviews;  -- rename back

-- =============================================================
-- 6. SHOW & DESCRIBE — Inspect structure (not DDL, but essential)
-- =============================================================

-- See all tables in current database
SHOW TABLES;

-- See column definitions of a table
DESCRIBE orders;

-- See the exact CREATE TABLE statement MySQL generated
SHOW CREATE TABLE order_items\G
