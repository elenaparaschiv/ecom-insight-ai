/*
Query:
    september_sales_analysis.sql

Purpose:
    Compare August and September 2026 sales and average order value.

Args:
    Completed orders from 2026-08-01 inclusive to 2026-10-01 exclusive.

Returns:
    sales_month, total_orders, sales_amount, average_order_value.

Grain:
    One row per month.
*/

SELECT DATE_TRUNC('month', o.order_ts)::DATE AS sales_month, COUNT(DISTINCT o.order_id) AS total_orders,
       ROUND(SUM(oi.quantity * oi.unit_price - oi.discount_amount),2) AS sales_amount,
       ROUND(SUM(oi.quantity * oi.unit_price - oi.discount_amount)/NULLIF(COUNT(DISTINCT o.order_id),0),2) AS average_order_value
FROM raw.orders o
JOIN raw.order_items oi ON o.order_id = oi.order_id
WHERE o.order_status = 'completed'  AND o.order_ts >= DATE '2026-08-01' AND o.order_ts < DATE '2026-10-01'
GROUP BY 1 ORDER BY 1;
