/*
Query:
    country_performance.sql

Purpose:
    Summarize completed-order sales by country.

Args:
    All completed orders.

Returns:
    country, total_orders, sales_amount, average_order_value.

Grain:
    One row per country.
*/

SELECT o.country, COUNT(DISTINCT o.order_id) AS total_orders,
 ROUND(SUM(oi.quantity * oi.unit_price - oi.discount_amount),2) AS sales_amount,
 ROUND(SUM(oi.quantity * oi.unit_price - oi.discount_amount)/NULLIF(COUNT(DISTINCT o.order_id),0),2) AS average_order_value
FROM raw.orders o
JOIN raw.order_items oi ON o.order_id = oi.order_id
WHERE o.order_status = 'completed'  GROUP BY 1 ORDER BY sales_amount DESC;
