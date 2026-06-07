#  SQL Playbook MySQL Edition

A personal reference repo covering every major SQL concept with real-world context.
Each folder contains working MySQL code + a README explaining **what it does**, **when to use it**, and **how it maps to a real project**.

> Built as a bridge between studying SQL and building production databases.

---

## 📁 Structure

| Folder | Concept |
|--------|---------|
| `00_setup/` | Sample database used across all examples |
| `01_ddl/` | CREATE, ALTER, DROP — defining your schema |
| `02_dml/` | INSERT, UPDATE, DELETE, REPLACE |
| `03_queries/` | SELECT, WHERE, ORDER BY, LIMIT, LIKE, IN, BETWEEN |
| `04_joins/` | INNER, LEFT, RIGHT, FULL, CROSS, SELF joins |
| `05_aggregations/` | COUNT, SUM, AVG, GROUP BY, HAVING |
| `06_subqueries/` | Scalar, correlated, EXISTS, IN subqueries |
| `07_ctes/` | WITH clauses, recursive CTEs |
| `08_window_functions/` | ROW_NUMBER, RANK, LAG, LEAD, OVER, PARTITION BY |
| `09_views/` | Simple views, updatable views |
| `10_indexes/` | B-tree indexes, composite indexes, EXPLAIN |
| `11_stored_procedures/` | Procedures, functions, IF/LOOP logic |
| `12_transactions/` | COMMIT, ROLLBACK, SAVEPOINT, isolation levels |
| `13_optimization/` | Query tuning, EXPLAIN ANALYZE, anti-patterns |

---

## 🏪 The Sample Database

All examples run against a fictional **e-commerce database** (`shopdb`) orders, customers, products, payments similar to what you'd build in a real project like Olist. The setup script is in `00_setup/`.

---

## How to Use This Repo

1. Run `00_setup/shopdb.sql` in MySQL Workbench or CLI to create the database
2. Open any concept folder read the `README.md` first for context
3. Run the `.sql` file and observe the output
4. Read the "Real Project Usage" section to understand where this shows up in production

---

## Requirements

- MySQL 8.0+
- MySQL Workbench or any MySQL-compatible client
