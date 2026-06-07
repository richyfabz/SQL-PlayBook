# 05 — Aggregations: GROUP BY, HAVING, Summary Queries

## What Aggregations Do

Aggregation functions **collapse multiple rows into a single summary value**. Instead of seeing 10 order rows, you see "10 orders worth ₦2.4M". This is the backbone of every analytics dashboard, report, and business metric.

## Functions Covered

| Function | What It Returns |
|----------|----------------|
| `COUNT(*)` | Number of rows |
| `COUNT(col)` | Number of non-NULL values in a column |
| `SUM(col)` | Total of all values |
| `AVG(col)` | Mean value |
| `MIN(col)` | Lowest value |
| `MAX(col)` | Highest value |

## The Critical Rule: WHERE vs HAVING

This is the most commonly confused distinction:

```
WHERE   →  filters ROWS before grouping     (operates on raw data)
HAVING  →  filters GROUPS after grouping    (operates on aggregated results)
```

```sql
-- Get categories where average product price > ₦50,000
-- (Can't use WHERE here because avg_price doesn't exist yet at that stage)
SELECT category_id, AVG(price) AS avg_price
FROM products
GROUP BY category_id
HAVING avg_price > 50000;
```

## GROUP BY Rules

Every column in `SELECT` that is **not** inside an aggregate function **must** appear in `GROUP BY`:

```sql
-- WRONG — city is selected but not grouped
SELECT city, COUNT(*) FROM customers;

-- CORRECT
SELECT city, COUNT(*) FROM customers GROUP BY city;
```

## WITH ROLLUP

`GROUP BY col WITH ROLLUP` automatically adds subtotal and grand total rows — essential for financial reports where you need column totals.

## When You Use This in a Real Project

| Business Question | Aggregation Pattern |
|-------------------|---------------------|
| "What's our total revenue this month?" | `SUM(amount) WHERE MONTH = ?` |
| "Which product has the most sales?" | `SUM(quantity) GROUP BY product_id ORDER BY DESC LIMIT 1` |
| "How many users signed up per month?" | `COUNT(*) GROUP BY YEAR(date), MONTH(date)` |
| "What's our average order value?" | `AVG(amount) FROM payments` |
| "Which customers have spent over ₦1M?" | `SUM(spend) GROUP BY customer HAVING SUM > 1000000` |
| "Revenue breakdown by payment method?" | `SUM GROUP BY method` |

In the Olist Financial Analytics project, aggregations will be your primary tool — daily revenue, monthly growth, category performance, seller rankings, and payment trends all come from this.

## Common Mistakes

- Using `WHERE` on an aggregate (`WHERE COUNT(*) > 5`) — use `HAVING` instead
- `COUNT(column)` vs `COUNT(*)` — if the column has NULLs, `COUNT(col)` gives a lower number; often this is intentional (e.g. counting only paid orders from a LEFT JOIN)
- Not including all non-aggregate SELECT columns in GROUP BY — gives unpredictable results in MySQL's default mode
- Rounding: `AVG()` returns many decimal places — wrap with `ROUND(AVG(col), 2)` for readable output
