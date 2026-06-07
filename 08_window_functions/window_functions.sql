-- =============================================================
-- FILE: 08_window_functions/window_functions.sql
-- CONCEPT: Window Functions
-- Keywords: OVER, PARTITION BY, ORDER BY, ROW_NUMBER, RANK,
--           DENSE_RANK, NTILE, LAG, LEAD, FIRST_VALUE, LAST_VALUE,
--           SUM/AVG/COUNT as window functions (running totals)
-- =============================================================

USE shopdb;

-- =============================================================
-- SYNTAX REMINDER
-- function_name() OVER (
--     PARTITION BY col    -- like GROUP BY but doesn't collapse rows
--     ORDER BY col        -- defines row order within each partition
--     ROWS/RANGE BETWEEN  -- optional frame
-- )
-- =============================================================

-- =============================================================
-- 1. ROW_NUMBER — Unique sequential number per partition
-- =============================================================

-- Rank each customer's orders by date (oldest = 1)
SELECT
    c.full_name,
    o.order_id,
    o.order_date,
    o.status,
    ROW_NUMBER() OVER (
        PARTITION BY o.customer_id
        ORDER BY o.order_date
    ) AS order_sequence
FROM orders o
JOIN customers c ON o.customer_id = c.customer_id;

-- =============================================================
-- 2. RANK vs DENSE_RANK — Handling ties
-- =============================================================

-- Product revenue ranking
WITH product_revenue AS (
    SELECT
        p.name,
        SUM(oi.quantity * oi.unit_price) AS revenue
    FROM order_items oi
    JOIN products p ON oi.product_id = p.product_id
    GROUP BY p.product_id, p.name
)
SELECT
    name,
    revenue,
    RANK()       OVER (ORDER BY revenue DESC) AS rank_with_gaps,    -- 1,2,2,4 (skips 3)
    DENSE_RANK() OVER (ORDER BY revenue DESC) AS rank_no_gaps       -- 1,2,2,3 (no skip)
FROM product_revenue;

-- =============================================================
-- 3. NTILE — Divide rows into N equal buckets
-- =============================================================

-- Split customers into 4 quartiles by lifetime spend
WITH customer_spend AS (
    SELECT
        c.customer_id,
        c.full_name,
        SUM(oi.quantity * oi.unit_price) AS total_spend
    FROM customers c
    JOIN orders o       ON c.customer_id = o.customer_id
    JOIN order_items oi ON o.order_id    = oi.order_id
    GROUP BY c.customer_id, c.full_name
)
SELECT
    full_name,
    total_spend,
    NTILE(4) OVER (ORDER BY total_spend DESC) AS spend_quartile  -- 1=top, 4=bottom
FROM customer_spend;

-- =============================================================
-- 4. LAG & LEAD — Access previous/next row's value
-- =============================================================

-- Month-over-month order count (need enough data to show pattern)
WITH monthly_orders AS (
    SELECT
        YEAR(order_date)    AS yr,
        MONTH(order_date)   AS mo,
        COUNT(*)            AS orders
    FROM orders
    GROUP BY yr, mo
)
SELECT
    yr,
    mo,
    orders,
    LAG(orders)  OVER (ORDER BY yr, mo) AS prev_month_orders,
    LEAD(orders) OVER (ORDER BY yr, mo) AS next_month_orders,
    orders - LAG(orders) OVER (ORDER BY yr, mo) AS mom_change
FROM monthly_orders;

-- =============================================================
-- 5. FIRST_VALUE / LAST_VALUE — First/last in window
-- =============================================================

-- For each order item, show the cheapest product in the same category
SELECT
    p.name,
    cat.name                          AS category,
    oi.unit_price,
    FIRST_VALUE(p.name) OVER (
        PARTITION BY p.category_id
        ORDER BY oi.unit_price ASC
        ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING
    )                                 AS cheapest_in_category
FROM order_items oi
JOIN products p   ON oi.product_id  = p.product_id
JOIN categories cat ON p.category_id = cat.category_id;

-- =============================================================
-- 6. Running Totals — SUM/AVG/COUNT as window functions
-- =============================================================

-- Running revenue total ordered by payment date
SELECT
    pay.paid_at,
    pay.amount,
    SUM(pay.amount) OVER (
        ORDER BY pay.paid_at
        ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
    ) AS running_total_revenue
FROM payments pay
ORDER BY pay.paid_at;

-- Running average order value (moving context)
SELECT
    order_id,
    amount,
    ROUND(AVG(amount) OVER (
        ORDER BY paid_at
        ROWS BETWEEN 2 PRECEDING AND CURRENT ROW  -- 3-row moving average
    ), 2) AS moving_avg_3
FROM payments
ORDER BY paid_at;

-- =============================================================
-- 7. Partitioned running totals — per customer
-- =============================================================

-- Each customer's cumulative spend over time
SELECT
    c.full_name,
    o.order_date,
    oi.quantity * oi.unit_price         AS order_value,
    SUM(oi.quantity * oi.unit_price) OVER (
        PARTITION BY c.customer_id
        ORDER BY o.order_date
        ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
    )                                   AS cumulative_spend
FROM customers c
JOIN orders o       ON c.customer_id = o.customer_id
JOIN order_items oi ON o.order_id    = oi.order_id
ORDER BY c.customer_id, o.order_date;

-- =============================================================
-- 8. Practical: Top 1 product per category (deduplication pattern)
-- =============================================================

WITH ranked_products AS (
    SELECT
        p.name,
        cat.name        AS category,
        p.price,
        ROW_NUMBER() OVER (
            PARTITION BY p.category_id
            ORDER BY p.price DESC
        ) AS rn
    FROM products p
    JOIN categories cat ON p.category_id = cat.category_id
)
SELECT category, name AS top_product, price
FROM ranked_products
WHERE rn = 1;
