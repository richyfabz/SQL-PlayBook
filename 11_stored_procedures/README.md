# 11 — Stored Procedures & Functions

## What They Are

**Stored Procedure** — a named block of SQL with optional logic (IF, LOOP, CURSOR) stored in the database and called with `CALL`.  
**Stored Function** — returns a single value, called inline in a `SELECT` like a built-in function.

Both are compiled once and stored in the DB, unlike queries that are parsed on every run.

## Procedure vs Function

| Feature | Procedure | Function |
|---------|-----------|----------|
| Called with | `CALL name()` | `SELECT name()` inline |
| Returns | Nothing (or OUT params) | A single value |
| Can have logic | ✅ | ✅ |
| Can contain DML (INSERT/UPDATE) | ✅ | ❌ (usually) |
| Used in queries | ❌ | ✅ |

## Parameter Types

```sql
IN  p_name TYPE   -- input only, can't be changed
OUT p_name TYPE   -- output only, set by procedure
INOUT p_name TYPE -- both input and output
```

## The DELIMITER Issue

MySQL uses `;` as a statement terminator. When writing procedures with multiple `;` inside, you must change the delimiter first:

```sql
DELIMITER $$

CREATE PROCEDURE my_proc()
BEGIN
    SELECT 1;  -- this semicolon ends a statement inside, not the CREATE
    SELECT 2;
END$$          -- $$ signals the end of the CREATE PROCEDURE

DELIMITER ;    -- restore normal delimiter
```

## Control Flow

```sql
IF condition THEN
    ...
ELSEIF condition THEN
    ...
ELSE
    ...
END IF;

WHILE condition DO
    ...
END WHILE;

LOOP
    IF done THEN LEAVE loop_label; END IF;
END LOOP;
```

## SIGNAL — Raise Custom Errors

```sql
SIGNAL SQLSTATE '45000'
    SET MESSAGE_TEXT = 'Custom error message';
```
`45000` is the generic "unhandled user error" state. Your application can catch this and show the message.

## When You Use This in a Real Project

| Use Case | Stored Procedure/Function |
|----------|--------------------------|
| Complex multi-step data pipeline | Procedure |
| Classifying customers into tiers | Function (used in SELECT) |
| Batch price updates | Procedure with CURSOR/LOOP |
| Enforcing business rules on status changes | Procedure with IF validation |
| Reusable revenue calculation | Function |
| Scheduled nightly data refresh | Procedure called by event scheduler |

## When NOT to Use Them

Many modern teams avoid heavy stored procedure logic because:
- Hard to version control alongside application code
- Harder to test and debug than application-layer code
- Business logic split between DB and app creates confusion

**Good rule:** Use stored procedures for pure data operations (bulk updates, reporting aggregations). Keep business logic in your application code.

## Common Mistakes

- Forgetting `DELIMITER $$` — the procedure definition breaks mid-way
- Missing `DECLARE` for all variables at the top of `BEGIN...END`
- Not handling the `NOT FOUND` condition in cursors — infinite loop
- Using functions with side effects (INSERT/UPDATE) — MySQL restricts this
- Calling `SIGNAL` without proper SQLSTATE — invalid states cause confusing errors
