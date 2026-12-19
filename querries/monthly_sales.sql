/*
Query:
    monthly_sales.sql

Purpose:
    Analyze monthly completed-order sales and seasonality.

Args:
    All available completed orders.

Returns:
    sales_month, total_orders, sales_amount (after discounts, before refunds).

Grain:
    One row per sales month.
*/

SELECT DATE_TRUNC('month', o.order_ts)::DATE AS sales_month,
       COUNT(DISTINCT o.order_id) AS total_orders,
       ROUND(SUM(oi.quantity * oi.unit_price - oi.discount_amount), 2) AS sales_amount
FROM raw.orders o
JOIN raw.order_items oi ON o.order_id = oi.order_id
WHERE o.order_status = 'completed' 
GROUP BY 1
ORDER BY 1;
