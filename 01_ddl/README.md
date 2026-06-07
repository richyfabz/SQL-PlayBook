# 01 — DDL: Data Definition Language

## What Is DDL?

DDL commands define and modify the **structure** of your database — tables, columns, constraints, indexes. They don't touch data; they define the container that holds data.

DDL is what you write **before** your application goes live.

## Commands Covered

| Command | What It Does |
|---------|-------------|
| `CREATE TABLE` | Creates a new table with columns, types, and constraints |
| `ALTER TABLE` | Adds, removes, or changes columns/indexes on an existing table |
| `DROP TABLE` | Permanently deletes a table and all its data |
| `TRUNCATE` | Empties a table (all rows deleted) but keeps the structure |
| `RENAME TABLE` | Renames a table |

## Key Concepts to Understand

### Data Types
Choosing the right type matters for storage efficiency and query speed:

| Use Case | Type |
|----------|------|
| IDs, counts | `INT` or `BIGINT` |
| Money/prices | `DECIMAL(10,2)` — never use FLOAT for money |
| Short text | `VARCHAR(n)` |
| Long text | `TEXT` |
| True/False flags | `TINYINT(1)` |
| Dates | `DATE` for dates, `DATETIME` for timestamps |
| Fixed choices | `ENUM('a','b','c')` |

### Constraints
Constraints are rules enforced at the database level — not in your app code, in the DB itself:

- `PRIMARY KEY` — unique identifier for each row, never NULL
- `NOT NULL` — column must always have a value
- `UNIQUE` — no two rows can have the same value
- `DEFAULT` — value used when none is provided
- `CHECK` — custom rule (e.g. `rating BETWEEN 1 AND 5`)
- `FOREIGN KEY` — links to another table, enforces referential integrity

### `ON DELETE CASCADE`
When a parent row is deleted, child rows are automatically deleted too.
Example: deleting a customer auto-deletes their wishlist items.
Use carefully — a wrong delete can wipe a lot of data.

## When You Use This in a Real Project

**Schema design phase** — before writing a single app query, you write DDL. In the Olist project you'll `CREATE TABLE` for orders, sellers, products, and payments, then define foreign keys to link them.

**Migrations** — when your app evolves, you `ALTER TABLE` to add columns (e.g. adding a `delivery_date` column to orders six months in). In production, migrations are versioned scripts, never ad-hoc commands.

**Environment resets** — `TRUNCATE` is used in testing to clear seed data between test runs without dropping the table.

## Common Mistakes

- Using `FLOAT` or `DOUBLE` for money — floating point rounding causes ₦0.01 errors at scale
- Forgetting `IF NOT EXISTS` on `CREATE` — your setup script will error if run twice
- Dropping a table that has foreign keys pointing to it — MySQL will refuse; you must drop child tables first
- `DROP TABLE` vs `TRUNCATE` — `DROP` removes the table entirely; `TRUNCATE` keeps the table, removes all rows
