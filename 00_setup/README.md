# 00 — Setup: The Sample Database (`shopdb`)

## What This Is

Before any SQL concept makes sense in isolation, you need a real database to run it against. `shopdb` is a fictional Nigerian e-commerce store — think a small Jumia. It has 7 tables that mirror what you'd build in a real project.

## Schema Overview

```
customers ──< orders ──< order_items >── products >── categories
                │
              payments
                
customers ──< reviews >── products
```

| Table | Purpose |
|-------|---------|
| `customers` | Who buys — includes city, state, active status |
| `categories` | Product categories with self-referencing parent (sub-categories) |
| `products` | What's for sale — price, stock, category |
| `orders` | Each purchase event — status lifecycle |
| `order_items` | Line items per order (many-to-many bridge) |
| `payments` | Payment record per order — method and amount |
| `reviews` | Customer ratings per product |

## Why This Schema?

Every concept in this playbook is demonstrated against these tables because:
- **Joins** are natural — orders connect customers to products
- **Aggregations** make sense — total revenue, avg rating, orders per customer
- **Window functions** shine — ranking customers by spend, running totals
- **Transactions** matter — payment + order update must succeed together
- **Indexes** are justified — searching orders by date, products by category

## How to Run

```bash
# From MySQL CLI
mysql -u root -p < 00_setup/shopdb.sql

# Or paste the file contents into MySQL Workbench
```

## Real Project Connection

When you build the Olist Financial Analytics project, your schema will be more complex but the pattern is the same — fact tables (orders, payments) connected to dimension tables (customers, products, sellers). Every query pattern you learn here transfers directly.
