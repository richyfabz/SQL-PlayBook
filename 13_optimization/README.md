# 13 — Optimization: Writing Fast SQL

## What This Is

Query optimization is the difference between a dashboard that loads in 200ms vs one that times out. This folder covers the most common performance anti-patterns and how to fix them.

## The Optimization Workflow

1. **Measure first** — run `EXPLAIN` or `EXPLAIN ANALYZE` before changing anything
2. **Find the bottleneck** — look for `ALL` in type, high `rows` estimates, `Using filesort`
3. **Fix the root cause** — add index, rewrite query, or restructure data
4. **Measure again** — confirm the improvement

Never guess. Always measure.

## Most Common Anti-Patterns

### 1. Function on Indexed Column
```sql
-- BREAKS index — wraps the column, MySQL can't seek into it
WHERE YEAR(order_date) = 2024

-- USES index — raw column compared to range
WHERE order_date >= '2024-01-01' AND order_date < '2025-01-01'
```

### 2. LIKE with Leading Wildcard
```sql
WHERE name LIKE '%phone%'  -- full table scan, can't use index
WHERE name LIKE 'iPhone%'  -- can use index (trailing wildcard only)
```

### 3. SELECT *
```sql
SELECT *                    -- fetches unused columns, breaks on schema change
SELECT id, name, price      -- explicit, fast, future-proof
```

### 4. Correlated Subquery in SELECT
Runs a subquery N times (once per row). Replace with a JOIN.

### 5. Deep OFFSET Pagination
```sql
LIMIT 20 OFFSET 10000  -- MySQL reads+discards 10,000 rows every time
```
Use keyset pagination (`WHERE id > last_seen_id`) instead.

## Reading EXPLAIN Output

| `type` value | Speed | Meaning |
|-------------|-------|---------|
| `const` | ⚡ Fastest | Primary key lookup |
| `eq_ref` | ⚡ Very fast | Unique index join |
| `ref` | ✅ Fast | Non-unique index |
| `range` | ✅ Good | Index range scan |
| `index` | ⚠️ Ok | Full index scan |
| `ALL` | 🔴 Slow | Full table scan — add an index |

## The Summary Table Pattern

For dashboards querying millions of rows — don't aggregate at query time. Pre-aggregate into a summary table and refresh it on a schedule:

```
Raw orders table (10M rows) → nightly aggregation → daily_revenue_summary (365 rows)
Dashboard hits the summary → instant
```

This is exactly how analytics platforms (Metabase, Tableau, Looker) work under the hood.

## When You Use This in the Olist Project

The Olist dataset has 100k+ orders. Without optimization:
- Financial summary queries will be slow
- Dashboard page loads will time out
- Complex joins across 5-6 tables will struggle

Your checklist for every query you write in Olist:
- [ ] Does every `WHERE` column have an index?
- [ ] Does every `JOIN ON` column have an index?
- [ ] Am I using functions on indexed columns? (rewrite to range)
- [ ] Does `EXPLAIN` show `ALL`? (add index)
- [ ] For dashboard queries: is a summary table better?

## Common Mistakes

- Optimizing before profiling — you might optimize the wrong query
- Adding indexes on every column — write performance degrades
- Forgetting `ANALYZE TABLE` after large data loads — stale statistics mislead the optimizer
- Thinking CTEs are faster — they're not; they're cleaner. MySQL often inlines them
- Not testing with production-scale data — a query that's fast on 1,000 rows may be slow on 1,000,000
