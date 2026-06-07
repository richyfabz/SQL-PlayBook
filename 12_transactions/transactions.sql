-- =============================================================
-- FILE: 12_transactions/transactions.sql
-- CONCEPT: Transactions
-- Keywords: START TRANSACTION, COMMIT, ROLLBACK, SAVEPOINT,
--           Isolation levels, LOCK IN SHARE MODE, FOR UPDATE
-- =============================================================

USE shopdb;

-- =============================================================
-- WHAT IS A TRANSACTION?
-- A transaction is a group of operations that either ALL succeed
-- or ALL fail. Never a partial outcome.
-- ACID = Atomicity, Consistency, Isolation, Durability
-- =============================================================

-- =============================================================
-- 1. Basic transaction — Commit on success
-- =============================================================

START TRANSACTION;

    -- Place a new order for customer 1
    INSERT INTO orders (customer_id, order_date, status)
    VALUES (1, NOW(), 'pending');

    -- Get the new order_id
    SET @new_order_id = LAST_INSERT_ID();

    -- Add items to the order
    INSERT INTO order_items (order_id, product_id, quantity, unit_price)
    VALUES (@new_order_id, 2, 1, 320000.00);

    -- Record the payment
    INSERT INTO payments (order_id, amount, method)
    VALUES (@new_order_id, 320000.00, 'card');

    -- Reduce stock
    UPDATE products
    SET stock_qty = stock_qty - 1
    WHERE product_id = 2;

COMMIT;  -- All 4 statements succeed together, or none of them do

-- Verify
SELECT @new_order_id AS new_order_id;

-- =============================================================
-- 2. Transaction with ROLLBACK — Undo on failure
-- =============================================================

START TRANSACTION;

    INSERT INTO orders (customer_id, order_date, status)
    VALUES (3, NOW(), 'pending');

    SET @order_id_2 = LAST_INSERT_ID();

    INSERT INTO order_items (order_id, product_id, quantity, unit_price)
    VALUES (@order_id_2, 99, 1, 500.00);  -- product_id 99 doesn't exist → FK violation

-- If the above fails, nothing was committed
ROLLBACK;  -- Undo everything — no orphan order left behind

-- =============================================================
-- 3. SAVEPOINT — Partial rollback within a transaction
-- =============================================================

START TRANSACTION;

    INSERT INTO orders (customer_id, order_date, status)
    VALUES (6, NOW(), 'pending');
    SET @order_id_3 = LAST_INSERT_ID();

    SAVEPOINT after_order;  -- mark a point we can roll back to

    INSERT INTO order_items (order_id, product_id, quantity, unit_price)
    VALUES (@order_id_3, 1, 1, 850000.00);

    SAVEPOINT after_item;

    -- Simulate something going wrong with payment
    -- ROLLBACK TO after_order;  -- would undo the item insert but keep the order

    -- Or roll back the entire thing
    ROLLBACK;

-- =============================================================
-- 4. Transaction in a Stored Procedure (realistic pattern)
-- =============================================================

DELIMITER $$

CREATE PROCEDURE IF NOT EXISTS sp_place_order(
    IN  p_customer_id  INT,
    IN  p_product_id   INT,
    IN  p_quantity     INT,
    IN  p_method       VARCHAR(20),
    OUT p_result       VARCHAR(200)
)
BEGIN
    DECLARE v_price        DECIMAL(10,2);
    DECLARE v_stock        INT;
    DECLARE v_total        DECIMAL(12,2);
    DECLARE v_order_id     INT;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET p_result = 'ERROR: Transaction rolled back due to an exception.';
    END;

    START TRANSACTION;

        -- Check stock
        SELECT price, stock_qty INTO v_price, v_stock
        FROM products WHERE product_id = p_product_id FOR UPDATE;  -- lock the row

        IF v_stock < p_quantity THEN
            SIGNAL SQLSTATE '45000'
                SET MESSAGE_TEXT = 'Insufficient stock';
        END IF;

        SET v_total = v_price * p_quantity;

        -- Create order
        INSERT INTO orders (customer_id, order_date, status)
        VALUES (p_customer_id, NOW(), 'pending');
        SET v_order_id = LAST_INSERT_ID();

        -- Add item
        INSERT INTO order_items (order_id, product_id, quantity, unit_price)
        VALUES (v_order_id, p_product_id, p_quantity, v_price);

        -- Record payment
        INSERT INTO payments (order_id, amount, method)
        VALUES (v_order_id, v_total, p_method);

        -- Deduct stock
        UPDATE products
        SET stock_qty = stock_qty - p_quantity
        WHERE product_id = p_product_id;

    COMMIT;

    SET p_result = CONCAT('SUCCESS: Order ', v_order_id, ' placed. Total: ₦', FORMAT(v_total, 2));
END$$

DELIMITER ;

-- Test it
CALL sp_place_order(2, 8, 2, 'card', @result);
SELECT @result;

-- =============================================================
-- 5. Isolation Levels — How transactions see each other
-- =============================================================

-- See current isolation level
SELECT @@transaction_isolation;

-- Set for the current session
SET SESSION TRANSACTION ISOLATION LEVEL READ COMMITTED;

/*
Isolation Levels (from least to most strict):

READ UNCOMMITTED
  - Sees uncommitted changes from other transactions
  - Risk: Dirty reads (you see data that might be rolled back)
  - Use: Almost never

READ COMMITTED (default in many DBs)
  - Only sees committed data
  - Risk: Non-repeatable reads (same query twice in transaction can give different results)
  - Use: Most web apps

REPEATABLE READ (MySQL default)
  - Same query within a transaction always returns same rows
  - Risk: Phantom reads (new rows inserted by others may appear)
  - Use: Financial reports, consistent snapshots

SERIALIZABLE
  - Strictest — transactions fully isolated, like running one at a time
  - Risk: Performance — lots of locking
  - Use: Critical financial operations where any anomaly is unacceptable
*/

-- Restore default
SET SESSION TRANSACTION ISOLATION LEVEL REPEATABLE READ;

-- =============================================================
-- 6. Locking — Prevent concurrent modification
-- =============================================================

-- FOR UPDATE: Lock selected rows for exclusive write access
-- Prevents other transactions from modifying these rows until COMMIT/ROLLBACK
START TRANSACTION;
    SELECT stock_qty FROM products WHERE product_id = 1 FOR UPDATE;
    -- Now update safely — no other session can change this row
    UPDATE products SET stock_qty = stock_qty - 1 WHERE product_id = 1;
COMMIT;

-- LOCK IN SHARE MODE: Allow others to read but not write
START TRANSACTION;
    SELECT * FROM orders WHERE order_id = 1 LOCK IN SHARE MODE;
    -- Others can read this row but can't update it while we hold the lock
COMMIT;
