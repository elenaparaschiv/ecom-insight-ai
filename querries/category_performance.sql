/*
Query:
    category_performance.sql

Purpose:
    Compare lifetime completed-order sales and estimated product profit by category.

Args:
    All completed orders.

Returns:
    category, total_orders, units_sold, sales_amount, gross_profit_before_refunds.

Grain:
    One row per product category.

Notes:
    Profit here excludes refunds, shipping, payment fees, and marketing costs.
*/

SELECT p.category, COUNT(DISTINCT o.order_id) AS total_orders,
 SUM(oi.quantity) AS units_sold,
 ROUND(SUM(oi.quantity * oi.unit_price - oi.discount_amount),2) AS sales_amount,
 ROUND(SUM(oi.quantity * oi.unit_price - oi.discount_amount - oi.quantity*p.unit_cost),2) AS gross_profit_before_refunds
FROM raw.orders o JOIN raw.order_items oi ON o.order_id=oi.order_id
JOIN raw.products p ON oi.product_id=p.product_id
WHERE o.order_status='completed' GROUP BY 1 ORDER BY sales_amount DESC;
