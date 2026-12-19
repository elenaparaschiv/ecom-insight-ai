/*
Query:
    revenue_driver_analysis.sql

Purpose:
    Decompose August-to-September sales change into order volume and AOV effects.

Args:
    Completed orders in August and September 2026.

Returns:
    august_orders, september_orders, august_aov, september_aov, august_sales, september_sales, sales_change, volume_effect, aov_effect.

Grain:
    One comparison row.

Notes:
    Volume-first decomposition; effects sum to sales change before rounding. Not causal attribution.
*/

WITH monthly AS (
 SELECT DATE_TRUNC('month',o.order_ts)::DATE AS sales_month,
        COUNT(DISTINCT o.order_id) AS orders,
        SUM(oi.quantity * oi.unit_price - oi.discount_amount) AS sales
 FROM raw.orders o JOIN raw.order_items oi ON o.order_id=oi.order_id
 WHERE o.order_status='completed' AND o.order_ts >= DATE '2026-08-01'
 AND o.order_ts < DATE '2026-10-01' GROUP BY 1
), metrics AS (SELECT *, sales/NULLIF(orders,0) AS aov FROM monthly),
comparison AS (
 SELECT MAX(CASE WHEN sales_month=DATE '2026-08-01' THEN orders END) AS august_orders,
        MAX(CASE WHEN sales_month=DATE '2026-09-01' THEN orders END) AS september_orders,
        MAX(CASE WHEN sales_month=DATE '2026-08-01' THEN sales END) AS august_sales,
        MAX(CASE WHEN sales_month=DATE '2026-09-01' THEN sales END) AS september_sales,
        MAX(CASE WHEN sales_month=DATE '2026-08-01' THEN aov END) AS august_aov,
        MAX(CASE WHEN sales_month=DATE '2026-09-01' THEN aov END) AS september_aov
 FROM metrics
)
SELECT august_orders, september_orders, ROUND(august_aov,2) AS august_aov,
 ROUND(september_aov,2) AS september_aov, ROUND(august_sales,2) AS august_sales,
 ROUND(september_sales,2) AS september_sales,
 ROUND(september_sales-august_sales,2) AS sales_change,
 ROUND((september_orders-august_orders)*august_aov,2) AS volume_effect,
 ROUND((september_aov-august_aov)*september_orders,2) AS aov_effect
FROM comparison;
