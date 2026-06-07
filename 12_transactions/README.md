# 12 — Transactions: All-or-Nothing Operations

## What Transactions Are

A transaction groups multiple SQL statements so they **either all succeed or all fail together**. No partial states. No orphaned records.

```sql
START TRANSACTION;
    INSERT INTO orders ...;
    INSERT INTO order_items ...;
    INSERT INTO payments ...;
    UPDATE products SET stock = stock - 1 ...;
COMMIT;   -- all 4 happen, or none do if any fails
```

## ACID Properties

| Property | Meaning |
|----------|---------|
| **Atomicity** | All statements in a transaction succeed, or all are rolled back |
| **Consistency** | Database moves from one valid state to another valid state |
| **Isolation** | Concurrent transactions don't interfere with each other |
| **Durability** | Once committed, data survives crashes |

## The Three Commands

```sql
START TRANSACTION   -- begin a transaction (turns off auto-commit)
COMMIT              -- make all changes permanent
ROLLBACK            -- undo all changes since START TRANSACTION
```

By default MySQL runs in **auto-commit** mode — every statement is its own transaction. `START TRANSACTION` temporarily disables this.

## SAVEPOINT — Partial Rollback

```sql
START TRANSACTION;
    INSERT ...;
    SAVEPOINT step1;
    UPDATE ...;        -- if this fails:
    ROLLBACK TO step1; -- undoes only the UPDATE, keeps the INSERT
COMMIT;
```

Useful in complex procedures where early steps should be preserved even if later steps fail.

## Why Transactions Are Critical

The classic example — placing an order:

```
1. Insert order row
2. Insert order_item rows
3. Insert payment row
4. Deduct product stock
```

Without a transaction: if step 3 fails, you have an order with items but no payment record and the stock was never adjusted. Your data is corrupted.

With a transaction: step 3 fails → entire operation rolls back → database is clean.

## Isolation Levels

Controls what a transaction can "see" from other concurrent transactions:

| Level | Dirty Read | Non-Repeatable Read | Phantom Read | Use When |
|-------|-----------|---------------------|-------------|---------|
| READ UNCOMMITTED | ✅ (risk) | ✅ | ✅ | Almost never |
| READ COMMITTED | ❌ | ✅ | ✅ | Most web apps |
| REPEATABLE READ | ❌ | ❌ | ✅ | MySQL default; reports |
| SERIALIZABLE | ❌ | ❌ | ❌ | Critical financial ops |

**MySQL's default is REPEATABLE READ** — a good balance for most applications.

## Row Locking

`FOR UPDATE` — lock rows before modifying them:
```sql
SELECT stock_qty FROM products WHERE product_id = 1 FOR UPDATE;
-- Row is now locked — other transactions must wait
UPDATE products SET stock_qty = stock_qty - 1 WHERE product_id = 1;
COMMIT;  -- lock released
```

Without this, two concurrent requests could both read `stock_qty = 1`, both decrement, and you end up with `stock_qty = -1`. This is a classic **race condition**.

## When You Use This in a Real Project

| Operation | Why Transactions Are Essential |
|-----------|-------------------------------|
| Placing an order | Order + items + payment must all succeed together |
| Fund transfer | Debit + credit must be atomic |
| Inventory update after sale | Stock deduction must match the order |
| Batch data migration | Either the entire migration succeeds, or nothing changes |
| Cancelling an order | Update status + restore stock + void payment |

## Common Mistakes

- Not using transactions for multi-step operations — leaves database in corrupt partial states when errors occur
- Holding transactions open for too long — keeps locks held, blocks other queries, causes timeouts
- Not handling exceptions in stored procedures — transaction stays open without COMMIT or ROLLBACK
- `FOR UPDATE` on the wrong rows — deadlocks occur when two transactions lock rows in opposite orders
- Not testing ROLLBACK scenarios — most developers only test the happy path
