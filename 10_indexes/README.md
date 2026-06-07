# 10 — Indexes: Query Speed & EXPLAIN

## What Indexes Are

An index is a separate data structure that MySQL maintains alongside your table. It works like a book's index — instead of scanning every page (every row) to find what you need, MySQL jumps directly to the right location.

**Without index:** "Check every row" → O(n) — gets slower as table grows  
**With index:** "Jump to matching rows" → O(log n) — stays fast as table grows

## Types Covered

| Type | Use Case |
|------|---------|
| Single-column | Filtering or sorting by one column |
| Composite | Queries that filter on multiple columns together |
| Unique | Enforce uniqueness AND speed up lookups |
| Full-text | Text search (replaces slow `LIKE '%...%'`) |
| Covering | Index holds all columns the query needs — never touches table |

## The Leftmost Prefix Rule (Composite Indexes)

A composite index on `(status, order_date)` acts as three indexes:
- `(status)` ✅
- `(status, order_date)` ✅
- `(order_date)` alone ❌ — does not use the index

**Design composite indexes based on your actual queries.** Put the most selective column (fewest distinct values... wait, actually: highest cardinality — most unique values) first for best filtering.

## Reading EXPLAIN Output

Always run `EXPLAIN` before optimizing. The most important columns:

```
type (best → worst):
  const   → primary key lookup         (single row, instant)
  eq_ref  → unique key lookup in join  (very fast)
  ref     → non-unique index lookup    (fast)
  range   → index range scan           (good)
  index   → full index scan            (ok)
  ALL     → full table scan            (SLOW — fix this)

key    → NULL means no index was used
rows   → estimated rows scanned (lower = better)

Extra (watch for):
  'Using index'     = covering index (great)
  'Using filesort'  = add index on ORDER BY column
  'Using temporary' = complex query, may need restructuring
```

## When to Add an Index

**Good candidates:**
- Columns in `WHERE` clauses you run frequently
- Columns in `JOIN ON` conditions
- Columns in `ORDER BY` when sorting large result sets
- Foreign key columns (MySQL doesn't auto-index FKs like PostgreSQL does)

**Don't index:**
- Columns rarely queried
- Small tables (< 1000 rows) — full scan is fine
- Columns with very low cardinality (e.g. `is_active` with only 0/1 values)
- Tables with very heavy INSERT/UPDATE loads — indexes slow down writes

## Indexes Have a Cost

Every index you add speeds up reads but **slows down writes** (INSERT, UPDATE, DELETE), because MySQL must update every index when data changes. Don't over-index.

## When You Use This in a Real Project

In the Olist project:
- Index `order_date` for all date-range financial queries
- Index `seller_id`, `customer_id` on orders for join performance
- Index `status` if you frequently filter by order status
- Run `EXPLAIN` on your slowest dashboard queries and fix them

A well-indexed database can handle millions of rows with sub-second queries. An unindexed one struggles at 100k rows.

## Common Mistakes

- No index on foreign key columns — MySQL doesn't auto-create them
- `LIKE '%text%'` with leading wildcard — impossible to index; use full-text search
- Creating indexes without checking if they're used — run `EXPLAIN` to confirm
- Too many indexes on a write-heavy table — degrades INSERT/UPDATE performance
- Not re-running `EXPLAIN` after adding an index — MySQL may still not use it if the table is small
