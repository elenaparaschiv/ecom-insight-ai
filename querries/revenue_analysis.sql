/*
Query:
    revenue_analysis.sql

Purpose:
    Calculate monthly gross sales, discounts, refunds, net revenue and estimated gross profit.

Args:
    All completed orders; returns attributed to original order month.

Returns:
    sales_month, gross_sales, discounts, sales_amount, refunds, net_revenue, gross_profit.

Grain:
    One row per original order month.

Notes:
    Refunds attributed to original sale month; gross profit assumes returned product cost is reversed.
*/

WITH items AS (
 SELECT DATE_TRUNC('month',o.order_ts)::DATE AS sales_month,
        oi.order_item_id, oi.quantity, oi.unit_price, oi.discount_amount, p.unit_cost
 FROM raw.orders o JOIN raw.order_items oi ON o.order_id=oi.order_id
 JOIN raw.products p ON oi.product_id=p.product_id
 WHERE o.order_status='completed'
), returns_by_item AS (
 SELECT order_item_id, SUM(refund_amount) AS refunds,
        SUM(return_quantity) AS returned_quantity
 FROM raw.returns GROUP BY 1
), monthly AS (
 SELECT i.sales_month, SUM(i.quantity*i.unit_price) AS gross_sales,
 SUM(i.discount_amount) AS discounts,
 SUM(COALESCE(r.refunds,0)) AS refunds,
 SUM((i.quantity-COALESCE(r.returned_quantity,0))*i.unit_cost) AS estimated_cogs
 FROM items i LEFT JOIN returns_by_item r ON i.order_item_id=r.order_item_id
 GROUP BY 1
)
SELECT sales_month, ROUND(gross_sales,2) AS gross_sales,
 ROUND(discounts,2) AS discounts,
 ROUND(gross_sales-discounts,2) AS sales_amount,
 ROUND(refunds,2) AS refunds,
 ROUND(gross_sales-discounts-refunds,2) AS net_revenue,
 ROUND(gross_sales-discounts-refunds-estimated_cogs,2) AS gross_profit
FROM monthly ORDER BY sales_month;
