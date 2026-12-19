/*
Query:
    monthly_sales_growth.sql

Purpose:
    Calculate month-over-month changes in completed-order sales.

Args:
    All months; first month has no prior comparison.

Returns:
    sales_month, total_orders, sales_amount, previous_month, sales_change, growth_pct.

Grain:
    One row per sales month.
*/

WITH monthly AS (
 SELECT DATE_TRUNC('month', o.order_ts)::DATE AS sales_month, COUNT(DISTINCT o.order_id) AS total_orders,
        SUM(oi.quantity * oi.unit_price - oi.discount_amount) AS sales_amount
 FROM raw.orders o
JOIN raw.order_items oi ON o.order_id = oi.order_id
WHERE o.order_status = 'completed'  GROUP BY 1
), comparison AS (
 SELECT *, LAG(sales_amount) OVER (ORDER BY sales_month) AS previous_month FROM monthly
)
SELECT sales_month, total_orders, ROUND(sales_amount,2) AS sales_amount,
       ROUND(previous_month,2) AS previous_month,
       ROUND(sales_amount - previous_month,2) AS sales_change,
       ROUND(100.0 * (sales_amount - previous_month)/NULLIF(previous_month,0),2) AS growth_pct
FROM comparison ORDER BY sales_month;
