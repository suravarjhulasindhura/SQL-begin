# SQL for Business Analysis

SQL practice on four relational databases that model common business systems, written as the questions a manager would actually ask.

| Database | Models | Tables |
|---|---|---|
| `sql_store` | An online store | customers, orders, order_items, products, shippers, order_statuses |
| `sql_invoicing` | B2B billing | clients, invoices, payments, payment_methods |
| `sql_hr` | Company org chart | employees, offices |
| `sql_inventory` | Stock levels | products |

## Business questions answered

All queries are in [`queries/business_analysis.sql`](queries/business_analysis.sql):

| # | Question | SQL techniques |
|---|---|---|
| 1 | Which products drive the most revenue, and what share of the total? | JOIN, GROUP BY, window function `SUM() OVER ()` |
| 2 | Who are our most valuable customers (spend, order count, AOV, rank)? | CTE, multi-table JOIN, `RANK()` |
| 3 | Which customers have never ordered (a re-engagement list)? | LEFT JOIN / anti-join |
| 4 | How are customers distributed across loyalty tiers? | CASE, aggregation |
| 5 | What share of orders has shipped, by status? | Conditional aggregation |
| 6 | Which products are low on stock? | Scalar subquery |
| 7 | How much does each client owe, and how many invoices are overdue? | Conditional aggregation, ratios |
| 8 | How do clients pay (payment-method mix)? | JOIN, window share |
| 9 | What is the running total billed over time? | Running total with `SUM() OVER (ORDER BY …)` |

Sample result (query 7, accounts receivable):

| client | invoices | billed | collected | outstanding | collection rate |
|---|---|---|---|---|---|
| Topiclounge | 6 | 980.02 | 138.39 | 841.63 | 14.1% |
| Vinte | 5 | 802.89 | 74.55 | 728.34 | 9.3% |
| Yadel | 5 | 705.90 | 148.44 | 557.46 | 21.0% |

## Run it

1. Install MySQL 8 (or use MySQL Workbench).
2. Run [`setup/create-databases.sql`](setup/create-databases.sql) to create and populate all four databases.
3. Run the queries in [`queries/business_analysis.sql`](queries/business_analysis.sql).

The setup scripts in `setup/` come from the online SQL course I followed.
