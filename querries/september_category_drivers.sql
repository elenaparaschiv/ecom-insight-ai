/*
Query:
    september_category_drivers.sql

Purpose:
    Identify category contributions to August-to-September 2026 sales change.

Args:
    Completed orders in August and September 2026.

Returns:
    category, august_sales, september_sales, sales_change, growth_pct, contribution_pct.

Grain:
    One row per category.

Notes:
    Sales after discounts, before refunds. Contribution to net sales change, not causal attribution.
*/

WITH segment_sales AS (
 SELECT p.category AS segment, DATE_TRUNC('month', o.order_ts)::DATE AS sales_month,
        SUM(oi.quantity * oi.unit_price - oi.discount_amount) AS sales_amount
 FROM raw.orders o JOIN raw.order_items oi ON o.order_id=oi.order_id
 JOIN raw.products p ON oi.product_id=p.product_id
 WHERE o.order_status='completed' AND o.order_ts >= DATE '2026-08-01' AND o.order_ts < DATE '2026-10-01'
 GROUP BY 1,2
), comparison AS (
 SELECT segment,
 SUM(CASE WHEN sales_month=DATE '2026-08-01' THEN sales_amount ELSE 0 END) AS august_sales,
 SUM(CASE WHEN sales_month=DATE '2026-09-01' THEN sales_amount ELSE 0 END) AS september_sales
 FROM segment_sales GROUP BY 1
), changes AS (
 SELECT *, september_sales-august_sales AS sales_change FROM comparison
)
SELECT segment AS category, ROUND(august_sales,2) AS august_sales,
 ROUND(september_sales,2) AS september_sales,
 ROUND(sales_change,2) AS sales_change,
 ROUND(100.0*sales_change/NULLIF(august_sales,0),2) AS growth_pct,
 ROUND(100.0*sales_change/NULLIF(SUM(sales_change) OVER (),0),2) AS contribution_pct
FROM changes ORDER BY sales_change ASC;
