/*
Query:
    revenue_reconciliation.sql

Purpose:
    Reconcile monthly sales-after-discount with gross sales minus discounts.

Args:
    All completed orders.

Returns:
    sales_month, sales_amount, reconciled_sales, difference.

Grain:
    One row per sales month.

Notes:
    Expected difference: 0.00. This is arithmetic consistency, not independent source reconciliation.
*/

WITH monthly_sales AS (
 SELECT DATE_TRUNC('month', o.order_ts)::DATE AS sales_month, SUM(oi.quantity * oi.unit_price - oi.discount_amount) AS sales_amount
 FROM raw.orders o
JOIN raw.order_items oi ON o.order_id = oi.order_id
WHERE o.order_status = 'completed'  GROUP BY 1
), components AS (
 SELECT DATE_TRUNC('month', o.order_ts)::DATE AS sales_month, SUM(oi.quantity*oi.unit_price) AS gross_sales,
 SUM(oi.discount_amount) AS discounts
 FROM raw.orders o
JOIN raw.order_items oi ON o.order_id = oi.order_id
WHERE o.order_status = 'completed'  GROUP BY 1
)
SELECT m.sales_month, ROUND(m.sales_amount,2) AS sales_amount,
 ROUND(c.gross_sales-c.discounts,2) AS reconciled_sales,
 ROUND(m.sales_amount-(c.gross_sales-c.discounts),2) AS difference
FROM monthly_sales m JOIN components c USING(sales_month)
ORDER BY m.sales_month;
