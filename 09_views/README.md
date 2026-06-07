# 09 — Views: Stored Queries as Virtual Tables

## What Views Are

A view is a **saved SELECT query that behaves like a table**. It stores no data — every time you query it, the underlying SQL runs. Views are a clean abstraction layer between raw tables and the people or tools that query them.

```sql
CREATE VIEW v_order_summary AS SELECT ...;
SELECT * FROM v_order_summary;  -- runs the underlying query
```

## Why Use Views

| Reason | Explanation |
|--------|-------------|
| **Simplify complex queries** | Write the JOIN once; every team member queries a clean view |
| **Hide raw tables** | BI tools (Power BI, Tableau) connect to views, not raw tables |
| **Security** | Grant access to a view without exposing sensitive columns (e.g. hide `email`) |
| **Consistency** | One definition of "monthly revenue" across all dashboards |
| **Refactoring** | Rename underlying tables without breaking queries using the view |

## Simple vs Complex Views

**Simple view** (single table, no GROUP BY) — can be updated through:
```sql
UPDATE v_active_customers SET city = 'Lagos' WHERE customer_id = 5;
```

**Complex view** (multiple tables, GROUP BY, aggregates, DISTINCT) — read-only; MySQL won't allow updates.

## `WITH CHECK OPTION`

Prevents inserting or updating rows that would fall **outside the view's WHERE clause** — protecting data integrity when users write through views.

```sql
CREATE VIEW v_lagos_customers AS
SELECT * FROM customers WHERE city = 'Lagos'
WITH CHECK OPTION;

-- Trying to insert a non-Lagos customer through this view → ERROR
```

## Views vs CTEs vs Stored Procedures

| Feature | View | CTE | Stored Procedure |
|---------|------|-----|-----------------|
| Persists | ✅ | ❌ | ✅ |
| Reusable across sessions | ✅ | ❌ | ✅ |
| Can contain logic/loops | ❌ | ❌ | ✅ |
| Can accept parameters | ❌ | ❌ | ✅ |
| Good for BI tools | ✅ | ❌ | ❌ |

## When You Use This in a Real Project

| Use Case | View |
|----------|------|
| Connect Power BI to a clean revenue summary | `v_monthly_revenue` |
| App shows product catalog with ratings | `v_product_performance` |
| Admin dashboard for customer health | `v_customer_ltv` |
| Finance report needs order totals | `v_order_summary` |
| Data team needs a denormalized flat table | Wide join view |

In the Olist project, you'll create views for each major report — financial summaries, seller performance, payment breakdowns — so your Power BI / Tableau dashboards connect to views, not raw tables.

## Naming Convention

Prefix view names with `v_` to distinguish them from tables:
- `v_order_summary`
- `v_product_performance`
- `v_monthly_revenue`

## Common Mistakes

- Treating views as a performance optimization — complex views that join 5 tables still run the full query each time; for performance, use materialized views or summary tables
- Not using `CREATE OR REPLACE` — if you use `CREATE VIEW` and it already exists, it errors; always use `CREATE OR REPLACE VIEW`
- Querying a view inside another view (nested views) — works but becomes hard to debug and can perform poorly
- Forgetting views are read-only when they use GROUP BY — trying to INSERT/UPDATE will fail
