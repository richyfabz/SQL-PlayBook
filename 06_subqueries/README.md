# 06 — Subqueries: Queries Within Queries

## What Subqueries Are

A subquery is a `SELECT` statement nested inside another SQL statement. They let you use the **result of one query as input to another**, solving problems that a single query can't handle alone.

## Types Covered

| Type | Where It Lives | Returns | Use Case |
|------|---------------|---------|----------|
| Scalar | `WHERE`, `SELECT`, `HAVING` | Single value | Compare a row to a computed value |
| Column | `WHERE ... IN (...)` | List of values | Filter against a set |
| Inline View | `FROM (subquery) AS alias` | A table | Treat a query result as a table |
| Correlated | `WHERE` or `SELECT` | Value per row | Per-row comparisons to related data |
| EXISTS | `WHERE EXISTS (...)` | TRUE/FALSE | Check for existence of related rows |

## When to Use Each Type

**Scalar** — "Is this row above average?"
```sql
WHERE price > (SELECT AVG(price) FROM products)
```

**Column (IN)** — "Give me rows that match this set"
```sql
WHERE customer_id IN (SELECT customer_id FROM orders WHERE status = 'delivered')
```

**Inline View** — "I need to aggregate, then filter on the aggregation"
```sql
FROM (SELECT customer_id, SUM(amount) AS total FROM payments GROUP BY customer_id) AS t
WHERE t.total > 500000
```
This is the alternative to CTEs — both solve the same problem.

**Correlated** — "Compare each row to its own group"
```sql
WHERE price > (SELECT AVG(price) FROM products p2 WHERE p2.category_id = p.category_id)
```
Expensive — runs once per row. Prefer JOINs or CTEs when possible.

**EXISTS** — "Does at least one related row exist?"
```sql
WHERE EXISTS (SELECT 1 FROM orders WHERE customer_id = c.customer_id)
```
Faster than `IN` on large datasets because it stops at the first match.

## Subqueries vs JOINs vs CTEs

These often solve the same problem differently:

```sql
-- Subquery approach
SELECT name FROM products
WHERE product_id IN (SELECT product_id FROM order_items);

-- JOIN approach (usually faster, more readable for simple cases)
SELECT DISTINCT p.name FROM products p
JOIN order_items oi ON p.product_id = oi.product_id;

-- CTE approach (cleanest for complex logic — see 07_ctes/)
WITH ordered_products AS (
    SELECT DISTINCT product_id FROM order_items
)
SELECT name FROM products
WHERE product_id IN (SELECT product_id FROM ordered_products);
```

**General rule:** JOINs > subqueries for performance on large tables. Correlated subqueries are the most expensive — avoid when a JOIN can replace them.

## When You Use This in a Real Project

| Business Question | Subquery Type |
|-------------------|--------------|
| "Products priced above category average?" | Correlated scalar |
| "Customers who never churned (have only delivered orders)?" | EXISTS |
| "Top 10 customers by lifetime value, then show their details?" | Inline view |
| "Orders that include a specific product?" | Column (IN) |
| "Revenue vs. store average per seller?" | Scalar in SELECT |

## Common Mistakes

- Correlated subqueries in SELECT on large tables — runs N times (once per row); extract to JOIN
- `NOT IN` with a subquery that can return NULLs — if any value in the list is NULL, `NOT IN` returns nothing; use `NOT EXISTS` instead
- Forgetting to alias inline views — MySQL requires every derived table to have an alias
- Using a subquery where a simple JOIN would work — adds complexity without benefit
