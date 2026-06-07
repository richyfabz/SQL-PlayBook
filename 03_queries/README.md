# 03 — Queries: SELECT, Filter, Sort, Paginate

## What This Is

`SELECT` is the most used statement in SQL. Everything else (joins, aggregations, window functions) builds on top of it. This folder covers the foundational filtering and retrieval patterns you'll write every day.

## Clauses Covered

| Clause | Purpose |
|--------|---------|
| `SELECT` | Choose which columns to return |
| `WHERE` | Filter rows by condition |
| `IN` | Match against a list of values |
| `BETWEEN` | Filter within a range |
| `LIKE` | Pattern match on strings |
| `IS NULL` | Check for missing values |
| `DISTINCT` | Deduplicate results |
| `ORDER BY` | Sort results |
| `LIMIT / OFFSET` | Paginate or cap results |
| `CASE` | Conditional logic inline |

## The Mental Model: How MySQL Executes a SELECT

Understanding *execution order* (not write order) is crucial for debugging:

```
1. FROM       → which table(s)?
2. WHERE      → filter rows before grouping
3. GROUP BY   → group filtered rows
4. HAVING     → filter after grouping
5. SELECT     → compute and pick columns
6. ORDER BY   → sort final results
7. LIMIT      → trim to requested count
```

This is why you **can't use a column alias in WHERE** — the alias is defined in step 5, but WHERE runs in step 2.

```sql
-- WRONG
SELECT price * 1.1 AS new_price FROM products WHERE new_price > 100000;

-- CORRECT
SELECT price * 1.1 AS new_price FROM products WHERE price * 1.1 > 100000;
```

## When You Use This in a Real Project

| Business Need | Query Pattern |
|---------------|--------------|
| Show active products in a category | `WHERE category_id = ? AND is_active = 1` |
| Search products by name | `WHERE name LIKE '%keyword%'` |
| Get orders from last 30 days | `WHERE order_date >= CURDATE() - INTERVAL 30 DAY` |
| Paginate a product listing (page 3, 20/page) | `LIMIT 20 OFFSET 40` |
| Classify orders by value for a report | `CASE WHEN ... END` |
| Find customers with no phone number | `WHERE phone IS NULL` |

## The CASE Statement

`CASE` turns conditional logic into a column. Instead of post-processing in Python or JavaScript, you push it to the database:

```sql
-- Use this in reports, dashboards, data exports
CASE
    WHEN revenue > 1000000 THEN 'High'
    WHEN revenue > 500000  THEN 'Medium'
    ELSE 'Low'
END AS revenue_band
```

In your Olist project, you'll use `CASE` heavily for payment method grouping, order status labels, and financial tier classifications.

## Common Mistakes

- `SELECT *` in production code — always name your columns; `*` breaks when schema changes
- Using `=` to check for NULL — `WHERE column = NULL` never matches; use `IS NULL`
- `BETWEEN` is inclusive — `BETWEEN 1 AND 10` includes both 1 and 10
- `LIKE '%text%'` with a leading `%` can't use an index — slow on large tables; covered in `10_indexes/`
- Forgetting that `ORDER BY` without `LIMIT` on large tables is expensive
