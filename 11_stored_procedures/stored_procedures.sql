-- =============================================================
-- FILE: 11_stored_procedures/stored_procedures.sql
-- CONCEPT: Stored Procedures & Functions
-- Keywords: CREATE PROCEDURE, CREATE FUNCTION, IN/OUT params,
--           IF/ELSEIF/ELSE, LOOP, WHILE, CURSOR, CALL
-- =============================================================

USE shopdb;

-- MySQL requires a different delimiter when defining procedures
-- so semicolons inside the body don't end the CREATE statement
DELIMITER $$

-- =============================================================
-- 1. Simple Procedure — No parameters
-- =============================================================

CREATE PROCEDURE IF NOT EXISTS sp_get_delivered_orders()
BEGIN
    SELECT
        o.order_id,
        c.full_name,
        o.order_date,
        SUM(oi.quantity * oi.unit_price) AS total
    FROM orders o
    JOIN customers c    ON o.customer_id = o.customer_id
    JOIN order_items oi ON o.order_id    = oi.order_id
    WHERE o.status = 'delivered'
    GROUP BY o.order_id, c.full_name, o.order_date;
END$$

-- =============================================================
-- 2. Procedure with IN parameters — Input only
-- =============================================================

CREATE PROCEDURE IF NOT EXISTS sp_orders_by_status(
    IN p_status VARCHAR(20)
)
BEGIN
    SELECT order_id, customer_id, order_date, status
    FROM orders
    WHERE status = p_status
    ORDER BY order_date DESC;
END$$

-- =============================================================
-- 3. Procedure with IN and OUT parameters
-- =============================================================

CREATE PROCEDURE IF NOT EXISTS sp_customer_total_spend(
    IN  p_customer_id INT,
    OUT p_total_spend DECIMAL(12,2),
    OUT p_order_count INT
)
BEGIN
    SELECT
        COALESCE(SUM(oi.quantity * oi.unit_price), 0),
        COUNT(DISTINCT o.order_id)
    INTO p_total_spend, p_order_count
    FROM orders o
    JOIN order_items oi ON o.order_id = oi.order_id
    WHERE o.customer_id = p_customer_id;
END$$

-- =============================================================
-- 4. Procedure with IF / ELSEIF / ELSE logic
-- =============================================================

CREATE PROCEDURE IF NOT EXISTS sp_update_order_status(
    IN p_order_id  INT,
    IN p_new_status VARCHAR(20)
)
BEGIN
    DECLARE v_current_status VARCHAR(20);

    -- Get current status
    SELECT status INTO v_current_status
    FROM orders WHERE order_id = p_order_id;

    -- Validate transition logic
    IF v_current_status = 'cancelled' THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Cannot update a cancelled order';

    ELSEIF v_current_status = 'delivered' THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Cannot update a delivered order';

    ELSE
        UPDATE orders
        SET status = p_new_status
        WHERE order_id = p_order_id;

        SELECT CONCAT('Order ', p_order_id, ' updated to: ', p_new_status) AS result;
    END IF;
END$$

-- =============================================================
-- 5. Stored Function — Returns a single value, used in queries
-- =============================================================

CREATE FUNCTION IF NOT EXISTS fn_order_total(p_order_id INT)
RETURNS DECIMAL(12,2)
READS SQL DATA
DETERMINISTIC
BEGIN
    DECLARE v_total DECIMAL(12,2);

    SELECT COALESCE(SUM(quantity * unit_price), 0)
    INTO v_total
    FROM order_items
    WHERE order_id = p_order_id;

    RETURN v_total;
END$$

-- =============================================================
-- 6. Function with business logic — categorize customer spend
-- =============================================================

CREATE FUNCTION IF NOT EXISTS fn_customer_tier(p_customer_id INT)
RETURNS VARCHAR(20)
READS SQL DATA
DETERMINISTIC
BEGIN
    DECLARE v_spend DECIMAL(12,2);
    DECLARE v_tier  VARCHAR(20);

    SELECT COALESCE(SUM(oi.quantity * oi.unit_price), 0)
    INTO v_spend
    FROM orders o
    JOIN order_items oi ON o.order_id = oi.order_id
    WHERE o.customer_id = p_customer_id;

    IF v_spend >= 1000000 THEN
        SET v_tier = 'Platinum';
    ELSEIF v_spend >= 500000 THEN
        SET v_tier = 'Gold';
    ELSEIF v_spend >= 100000 THEN
        SET v_tier = 'Silver';
    ELSE
        SET v_tier = 'Bronze';
    END IF;

    RETURN v_tier;
END$$

-- =============================================================
-- 7. Procedure with WHILE loop — Batch processing pattern
-- =============================================================

CREATE PROCEDURE IF NOT EXISTS sp_apply_price_increase(
    IN p_category_id   INT,
    IN p_percent       DECIMAL(5,2)
)
BEGIN
    DECLARE v_product_id INT;
    DECLARE v_done BOOLEAN DEFAULT FALSE;

    -- Cursor: iterate over products in category
    DECLARE product_cursor CURSOR FOR
        SELECT product_id FROM products WHERE category_id = p_category_id;

    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_done = TRUE;

    OPEN product_cursor;

    price_loop: LOOP
        FETCH product_cursor INTO v_product_id;
        IF v_done THEN
            LEAVE price_loop;
        END IF;

        UPDATE products
        SET price = price * (1 + p_percent / 100)
        WHERE product_id = v_product_id;
    END LOOP;

    CLOSE product_cursor;

    SELECT CONCAT('Prices updated for category ', p_category_id) AS result;
END$$

DELIMITER ;

-- =============================================================
-- CALLING THE PROCEDURES & FUNCTIONS
-- =============================================================

-- Call procedure (no params)
CALL sp_get_delivered_orders();

-- Call with IN param
CALL sp_orders_by_status('delivered');

-- Call with OUT params
CALL sp_customer_total_spend(1, @total, @count);
SELECT @total AS total_spend, @count AS order_count;

-- Call status update
CALL sp_update_order_status(5, 'shipped');

-- Use function in a SELECT (like a computed column)
SELECT
    order_id,
    status,
    fn_order_total(order_id) AS total
FROM orders;

-- Use tier function
SELECT
    customer_id,
    full_name,
    fn_customer_tier(customer_id) AS tier
FROM customers;

-- =============================================================
-- Inspect and drop
-- =============================================================
SHOW PROCEDURE STATUS WHERE Db = 'shopdb';
SHOW FUNCTION STATUS WHERE Db = 'shopdb';

-- DROP PROCEDURE IF EXISTS sp_get_delivered_orders;
-- DROP FUNCTION  IF EXISTS fn_order_total;
