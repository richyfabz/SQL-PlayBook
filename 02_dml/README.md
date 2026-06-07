# 02 — DML: Data Manipulation Language

## What Is DML?

DML commands **add, change, and remove data** inside your tables. If DDL builds the container, DML fills it and maintains it.

These are the commands your application runs constantly — every signup, purchase, update, and deletion goes through DML.

## Commands Covered

| Command | What It Does |
|---------|-------------|
| `INSERT` | Adds one or more new rows |
| `INSERT ... ON DUPLICATE KEY UPDATE` | Upsert — insert if new, update if exists |
| `UPDATE` | Modifies values in existing rows |
| `DELETE` | Removes rows that match a condition |
| `REPLACE` | Inserts a row, or fully replaces it if the key already exists |

## Key Patterns to Know

### Always Name Your Columns on INSERT
```sql
-- BAD — breaks if column order ever changes
INSERT INTO products VALUES (NULL, 'Chair', 3, 95000.00, 10, NOW());

-- GOOD — explicit, safe, readable
INSERT INTO products (name, category_id, price, stock_qty)
VALUES ('Chair', 3, 95000.00, 10);
```

### Always Use WHERE on UPDATE and DELETE
Forgetting `WHERE` is one of the most common and costly database mistakes.
```sql
-- This updates EVERY row in the table
UPDATE products SET price = 0;

-- This correctly updates one product
UPDATE products SET price = 95000.00 WHERE product_id = 9;
```

In production, many teams enforce `sql_safe_updates = ON` in MySQL so it rejects UPDATE/DELETE without a WHERE clause.

### The Upsert Pattern
`INSERT ... ON DUPLICATE KEY UPDATE` is extremely common in real apps:
- Syncing data from an external API (insert new records, update existing ones)
- Incrementing a counter (page views, cart quantity)
- Maintaining a summary table that gets refreshed periodically

### INSERT ... SELECT
Powerful for populating derived/summary tables from raw data — you'll use this heavily when building reporting databases like Olist.

## When You Use This in a Real Project

| App Event | DML Command |
|-----------|-------------|
| User signs up | `INSERT INTO customers` |
| User updates profile | `UPDATE customers SET ...` |
| Item added to cart → order placed | `INSERT INTO orders`, `INSERT INTO order_items` |
| Order status changes | `UPDATE orders SET status = 'shipped'` |
| User deletes account | `DELETE FROM customers` (with cascade) |
| Daily analytics refresh | `INSERT ... SELECT` or `REPLACE INTO` summary tables |

## DELETE vs TRUNCATE vs DROP

| Command | Removes Rows | Keeps Structure | Rollback-able | Resets Auto-Inc |
|---------|-------------|-----------------|---------------|-----------------|
| `DELETE` | ✅ (with WHERE) | ✅ | ✅ | ❌ |
| `TRUNCATE` | ✅ (all rows) | ✅ | ❌ | ✅ |
| `DROP` | ✅ (all rows) | ❌ | ❌ | N/A |

## Common Mistakes

- `UPDATE` or `DELETE` without a `WHERE` clause — always double-check
- Using `REPLACE` when you only want to update one column — it deletes + reinserts the whole row, which can reset fields you didn't intend to change
- Inserting rows that violate foreign key constraints — e.g., inserting an order with a `customer_id` that doesn't exist
- Forgetting that `DELETE` fires triggers and checks foreign keys, while `TRUNCATE` does not
