# 04 — JOINs: Combining Tables

## What JOINs Do

Your data lives in separate tables for a reason (normalization — no duplication). JOINs are how you **pull related data back together** when you need it. Almost every real query you write will have at least one join.

## Visual Guide

Given two tables — `customers` (A) and `orders` (B):

```
A = {1, 2, 3, 4}   (customers)
B = {2, 3, 5}      (orders — only customers 2, 3, 5 ordered)

INNER JOIN  →  {2, 3}         — only the overlap
LEFT JOIN   →  {1, 2, 3, 4}   — all of A, B matched where possible (1, 4 get NULL)
RIGHT JOIN  →  {2, 3, 5}      — all of B, A matched where possible (5 gets NULL)
FULL OUTER  →  {1, 2, 3, 4, 5} — everything
```

## JOIN Types

| Type | Returns | Use When |
|------|---------|----------|
| `INNER JOIN` | Only matching rows from both tables | You only care about rows that have a match |
| `LEFT JOIN` | All left rows + matched right rows | You want everything from the main table, even unmatched |
| `RIGHT JOIN` | All right rows + matched left rows | Rarely used — just flip to LEFT JOIN instead |
| `FULL OUTER` | All rows from both (UNION trick in MySQL) | Auditing — find mismatches in both directions |
| `CROSS JOIN` | Every combination | Generating combinations, matrix queries |
| `SELF JOIN` | Same table joined to itself | Hierarchies, org charts, parent-child relationships |

## The NULL Trick (Finding Unmatched Rows)

This is one of the most useful patterns in analytics:

```sql
-- Find customers who have NEVER placed an order
SELECT c.full_name
FROM customers c
LEFT JOIN orders o ON c.customer_id = o.customer_id
WHERE o.order_id IS NULL;
```

`LEFT JOIN` includes all customers. Where there's no matching order, `order_id` is NULL. Filter for NULLs = find the gaps.

Use this for: inactive users, unsold products, unpaid orders, products with no reviews.

## JOIN Performance Rule

Always join on **indexed columns**. Primary keys are indexed by default. Foreign keys in MySQL are indexed if you declare them with `FOREIGN KEY`. Joining on unindexed columns causes full table scans — slow on large tables.

## When You Use This in a Real Project

| Business Query | Join Needed |
|----------------|-------------|
| "Show me order details with customer info" | `orders JOIN customers` |
| "Which products have never been sold?" | `products LEFT JOIN order_items WHERE order_id IS NULL` |
| "Show revenue per category" | `order_items JOIN products JOIN categories` |
| "Find all orders with no payment recorded" | `orders LEFT JOIN payments WHERE payment_id IS NULL` |
| "List sub-categories under Electronics" | `categories SELF JOIN ON parent_id` |

In the Olist project, you'll routinely join 4–6 tables — orders → order_items → products → sellers → customers → payments. Understanding which join type to use at each step determines whether you get the right row count.

## Common Mistakes

- Using `INNER JOIN` when you should use `LEFT JOIN` — you silently drop rows with no match and wonder why counts are off
- Forgetting the `ON` condition — produces a CROSS JOIN (all combinations), which explodes row count
- Joining on non-indexed columns — works but becomes slow as data grows
- Ambiguous column names when two tables have the same column name — always use `table.column` or alias your tables
