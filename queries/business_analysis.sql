-- =====================================================================
-- Business analysis queries on the course databases (MySQL 8+)
-- Databases: sql_store (e-commerce orders), sql_invoicing (B2B billing)
-- Covers: joins, aggregation, CASE, subqueries, CTEs, window functions
-- =====================================================================

-- ---------------------------------------------------------------------
-- 1. Revenue by product: which products bring in the most money?
-- ---------------------------------------------------------------------
USE sql_store;

SELECT p.name                               AS product,
       SUM(oi.quantity)                     AS units_sold,
       SUM(oi.quantity * oi.unit_price)     AS revenue,
       ROUND(100 * SUM(oi.quantity * oi.unit_price)
             / SUM(SUM(oi.quantity * oi.unit_price)) OVER (), 1) AS revenue_share_pct
FROM order_items oi
JOIN products p ON p.product_id = oi.product_id
GROUP BY p.product_id, p.name
ORDER BY revenue DESC;

-- ---------------------------------------------------------------------
-- 2. Customer value: total spend, order count, and rank per customer
-- ---------------------------------------------------------------------
WITH customer_spend AS (
    SELECT c.customer_id,
           CONCAT(c.first_name, ' ', c.last_name) AS customer,
           c.state,
           COUNT(DISTINCT o.order_id)             AS orders,
           SUM(oi.quantity * oi.unit_price)       AS total_spend
    FROM customers c
    JOIN orders o       ON o.customer_id = c.customer_id
    JOIN order_items oi ON oi.order_id   = o.order_id
    GROUP BY c.customer_id, c.first_name, c.last_name, c.state
)
SELECT customer, state, orders, total_spend,
       ROUND(total_spend / orders, 2)             AS avg_order_value,
       RANK() OVER (ORDER BY total_spend DESC)    AS spend_rank
FROM customer_spend
ORDER BY spend_rank;

-- ---------------------------------------------------------------------
-- 3. Customers who have never ordered (re-engagement list)
-- ---------------------------------------------------------------------
SELECT c.customer_id, c.first_name, c.last_name, c.city, c.state, c.points
FROM customers c
LEFT JOIN orders o ON o.customer_id = c.customer_id
WHERE o.order_id IS NULL;

-- ---------------------------------------------------------------------
-- 4. Loyalty tiers from points, with customers per tier
-- ---------------------------------------------------------------------
SELECT CASE
           WHEN points >= 3000 THEN 'Gold'
           WHEN points >= 2000 THEN 'Silver'
           ELSE 'Bronze'
       END        AS loyalty_tier,
       COUNT(*)   AS customers,
       ROUND(AVG(points)) AS avg_points
FROM customers
GROUP BY loyalty_tier
ORDER BY avg_points DESC;

-- ---------------------------------------------------------------------
-- 5. Fulfillment: share of orders shipped, by order status
-- ---------------------------------------------------------------------
SELECT os.name                                        AS status,
       COUNT(*)                                       AS orders,
       SUM(CASE WHEN o.shipped_date IS NOT NULL THEN 1 ELSE 0 END) AS shipped
FROM orders o
JOIN order_statuses os ON os.order_status_id = o.status
GROUP BY os.name
ORDER BY orders DESC;

-- ---------------------------------------------------------------------
-- 6. Inventory risk: products whose stock is below average
-- ---------------------------------------------------------------------
SELECT name, quantity_in_stock, unit_price
FROM products
WHERE quantity_in_stock < (SELECT AVG(quantity_in_stock) FROM products)
ORDER BY quantity_in_stock;

-- ---------------------------------------------------------------------
-- 7. Accounts receivable: outstanding balance and overdue invoices per client
-- ---------------------------------------------------------------------
USE sql_invoicing;

SELECT c.name                                             AS client,
       COUNT(i.invoice_id)                                AS invoices,
       SUM(i.invoice_total)                               AS billed,
       SUM(i.payment_total)                               AS collected,
       SUM(i.invoice_total - i.payment_total)             AS outstanding,
       ROUND(100 * SUM(i.payment_total) / SUM(i.invoice_total), 1) AS collection_rate_pct,
       SUM(CASE WHEN i.payment_total < i.invoice_total
                 AND i.due_date < '2019-12-31' THEN 1 ELSE 0 END) AS overdue_invoices
FROM clients c
JOIN invoices i ON i.client_id = c.client_id
GROUP BY c.client_id, c.name
ORDER BY outstanding DESC;

-- ---------------------------------------------------------------------
-- 8. Payment mix: how clients pay
-- ---------------------------------------------------------------------
SELECT pm.name                 AS payment_method,
       COUNT(*)                AS payments,
       SUM(p.amount)           AS amount,
       ROUND(100 * SUM(p.amount) / SUM(SUM(p.amount)) OVER (), 1) AS amount_share_pct
FROM payments p
JOIN payment_methods pm ON pm.payment_method_id = p.payment_method
GROUP BY pm.name
ORDER BY amount DESC;

-- ---------------------------------------------------------------------
-- 9. Running total of invoiced amount over time
-- ---------------------------------------------------------------------
SELECT invoice_date,
       invoice_total,
       SUM(invoice_total) OVER (ORDER BY invoice_date, invoice_id) AS running_total_billed
FROM invoices
ORDER BY invoice_date, invoice_id;
