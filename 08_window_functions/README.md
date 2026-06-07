# 08 — Window Functions: Analytics Without Collapsing Rows

## What Window Functions Are

Window functions perform calculations **across a set of rows related to the current row** — without collapsing those rows into one like `GROUP BY` does.

```
GROUP BY:         10 rows → 1 summary row
Window function:  10 rows → 10 rows, each enriched with a calculated value
```

## Anatomy of a Window Function

```sql
function_name() OVER (
    PARTITION BY column   -- divide rows into groups (like GROUP BY, but rows are kept)
    ORDER BY column       -- define order within each partition
    ROWS BETWEEN ...      -- optional: define the frame (which rows count)
)
```

- **No `PARTITION BY`** = entire result set is one window
- **`PARTITION BY col`** = separate window per unique value of `col`
- **`ORDER BY` in OVER** = defines row order for RANK, LAG, running totals (different from outer ORDER BY)

## Functions Covered

| Function | What It Does |
|----------|-------------|
| `ROW_NUMBER()` | Unique number per row, 1-N, no ties |
| `RANK()` | Rank with gaps on ties (1,2,2,4) |
| `DENSE_RANK()` | Rank without gaps on ties (1,2,2,3) |
| `NTILE(n)` | Divide rows into N buckets |
| `LAG(col, n)` | Value from n rows before current row |
| `LEAD(col, n)` | Value from n rows after current row |
| `FIRST_VALUE(col)` | First value in the window frame |
| `LAST_VALUE(col)` | Last value in the window frame |
| `SUM() OVER (...)` | Running/cumulative total |
| `AVG() OVER (...)` | Running/moving average |
| `COUNT() OVER (...)` | Running count |

## The Deduplication Pattern (Most Useful Trick)

Get the top N rows per group — e.g. the best-selling product per category, the most recent order per customer:

```sql
WITH ranked AS (
    SELECT *, ROW_NUMBER() OVER (PARTITION BY category_id ORDER BY revenue DESC) AS rn
    FROM ...
)
SELECT * FROM ranked WHERE rn = 1;  -- top 1 per category
```

This pattern replaces complex subqueries and is used everywhere in analytics.

## Running Totals Frame Syntax

```sql
ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW  -- cumulative total
ROWS BETWEEN 2 PRECEDING AND CURRENT ROW          -- 3-row moving window
ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING  -- entire partition
```

## When You Use This in a Real Project

| Business Need | Window Function |
|---------------|----------------|
| Rank sellers by revenue | `RANK() OVER (ORDER BY revenue DESC)` |
| Running revenue total on a dashboard | `SUM(amount) OVER (ORDER BY date)` |
| Month-over-month growth | `LAG(revenue) OVER (ORDER BY month)` |
| Top product per category | `ROW_NUMBER() OVER (PARTITION BY category ORDER BY sales DESC)` |
| Customer segmentation quartiles | `NTILE(4) OVER (ORDER BY spend DESC)` |
| Show previous order status per customer | `LAG(status) OVER (PARTITION BY customer_id ORDER BY date)` |

Window functions are the **most-used feature in analytics SQL**. In the Olist project, you'll use them for revenue trends, seller rankings, customer cohort analysis, and financial KPIs.

## KEY Difference: Window vs GROUP BY

```sql
-- GROUP BY: collapses to one row per customer
SELECT customer_id, SUM(amount) FROM payments GROUP BY customer_id;

-- Window: keeps all rows, adds cumulative column to each
SELECT customer_id, amount, SUM(amount) OVER (PARTITION BY customer_id ORDER BY paid_at)
FROM payments;
```

## Common Mistakes

- Using window functions in `WHERE` — not allowed; wrap in a CTE or subquery, then filter
- Forgetting `ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING` for `LAST_VALUE` — by default the frame ends at the current row, not the partition end
- Confusing `ORDER BY` inside `OVER()` with the query's final `ORDER BY` — they're independent
- `RANK` vs `DENSE_RANK` — if you care about position counts (top 10%), use `DENSE_RANK`; if you care about absolute rank, use `RANK`
