/*
 Purpose:
 Calculate monthly gross sales, discounts, refunds,
 net revenue and estimated gross profit.
 
 Args:
 None. Uses all available completed orders.
 
 Returns:
 sales_month  - Month of the original order
 gross_sales  - Sales before discounts
 discounts    - Total discounts
 sales_amount - Sales after discounts, before refunds
 refunds      - Refunds associated with those order items
 net_revenue  - Sales after discounts and refunds
 gross_profit - Estimated profit after refunds and
 associated returned-product cost reversal
 
 Grain:
 One row per original order month.
 
 Notes:
 Refunds are attributed to the original order month,
 not the month in which the return occurred.
 
 This is an analytical cohort view, not a cash-flow
 or accounting recognition report.
 */
WITH sales AS (
    SELECT DATE_TRUNC('month', o.order_ts)::DATE AS sales_month,
        oi.order_item_id,
        oi.quantity,
        p.unit_cost,
        oi.quantity * oi.unit_price AS gross_sales,
        oi.discount_amount AS discounts
    FROM raw.orders o
        JOIN raw.order_items oi ON o.order_id = oi.order_id
        JOIN raw.products p ON oi.product_id = p.product_id
    WHERE o.order_status = 'completed'
),
refunds_by_item AS (
    SELECT order_item_id,
        SUM(refund_amount) AS refund_amount,
        SUM(return_quantity) AS returned_quantity
    FROM raw.returns
    GROUP BY order_item_id
),
monthly_financials AS (
    SELECT s.sales_month,
        SUM(s.gross_sales) AS gross_sales,
        SUM(s.discounts) AS discounts,
        SUM(
            COALESCE(r.refund_amount, 0)
        ) AS refunds,
        SUM(
            s.quantity * s.unit_cost - COALESCE(r.returned_quantity, 0) * s.unit_cost
        ) AS estimated_cogs
    FROM sales s
        LEFT JOIN refunds_by_item r ON s.order_item_id = r.order_item_id
    GROUP BY s.sales_month
)
SELECT sales_month,
    ROUND(gross_sales, 2) AS gross_sales,
    ROUND(discounts, 2) AS discounts,
    ROUND(gross_sales - discounts, 2) AS sales_amount,
    ROUND(refunds, 2) AS refunds,
    ROUND(
        gross_sales - discounts - refunds,
        2
    ) AS net_revenue,
    ROUND(
        gross_sales - discounts - refunds - estimated_cogs,
        2
    ) AS gross_profit
FROM monthly_financials
ORDER BY sales_month;