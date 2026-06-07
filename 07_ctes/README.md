# 07 — CTEs: Common Table Expressions

## What CTEs Are

A CTE (`WITH` clause) lets you **name a subquery and reference it by name** later in the same statement. Think of it as a temporary named result set that only exists for the duration of that one query.

```sql
WITH cte_name AS (
    SELECT ...
)
SELECT * FROM cte_name WHERE ...;
```

## CTEs vs Subqueries vs Views

| Feature | Subquery | CTE | View |
|---------|----------|-----|------|
| Named | ❌ | ✅ | ✅ |
| Reusable in same query | ❌ | ✅ | ✅ |
| Persists after query | ❌ | ❌ | ✅ |
| Can chain multiple | Awkward | ✅ | Only via joins |
| Recursive | ❌ | ✅ | ❌ |
| Readability | Low (nested) | High | High |

## Why CTEs Are Better Than Deeply Nested Subqueries

```sql
-- Without CTE (hard to follow)
SELECT * FROM (
    SELECT customer_id, SUM(amount) AS total
    FROM (
        SELECT o.customer_id, p.amount
        FROM orders o JOIN payments p ON o.order_id = p.order_id
    ) AS base
    GROUP BY customer_id
) AS summary
WHERE total > 500000;

-- With CTE (reads like steps)
WITH base AS (
    SELECT o.customer_id, p.amount
    FROM orders o JOIN payments p ON o.order_id = p.order_id
),
summary AS (
    SELECT customer_id, SUM(amount) AS total
    FROM base
    GROUP BY customer_id
)
SELECT * FROM summary WHERE total > 500000;
```

The CTE version reads like a recipe — each step named and clear.

## Recursive CTEs

Recursive CTEs are the **only clean way** to traverse hierarchical data (trees) in SQL:
- Category trees (parent → sub-categories)
- Org charts (manager → employee)
- Threaded comments (comment → replies)
- Bill of materials

The structure is always:
1. **Anchor**: the starting rows (root nodes)
2. `UNION ALL`
3. **Recursive part**: join children to already-found parents

MySQL requires `WITH RECURSIVE` (not just `WITH`) when recursion is involved.

## When You Use This in a Real Project

| Problem | CTE Pattern |
|---------|------------|
| Multi-step analytics (build up to a result) | Multiple chained CTEs |
| Rank customers by spend, then show details | CTE for ranking + outer query for details |
| Traverse category hierarchy for a breadcrumb | Recursive CTE |
| Clean up a complex correlated subquery | Replace with CTE |
| Reuse the same subquery twice in one query | CTE (define once, reference twice) |

In the Olist project, CTEs will be essential for financial pipelines — e.g. calculate daily revenue → then weekly roll-up → then month-over-month change, all in one clean statement.

## Common Mistakes

- Referencing a CTE before it's defined (must be defined above where it's used)
- Forgetting `WITH RECURSIVE` for self-referencing CTEs — MySQL throws a syntax error
- Using CTEs when a simple JOIN would do — CTEs aren't faster, they're clearer; don't add them unnecessarily
- Missing the recursion termination condition — an infinite recursive CTE will hit MySQL's `cte_max_recursion_depth` limit (default 1000)
