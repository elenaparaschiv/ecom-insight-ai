/*
 Purpose:
 Analyze month-over-month sales growth and identify
 significant increases or decreases in revenue.
 
 Args:
 None. Uses all available completed orders.
 
 Returns:
 sales_month      - Month of the sale
 total_orders     - Number of completed orders
 sales_amount     - Sales after discounts, before refunds
 previous_month   - Previous month's sales amount
 sales_change     - Absolute revenue difference
 growth_pct       - Percentage change from previous month
 
 Grain:
 One row per sales month.
 */
WITH monthly_sales AS (
    SELECT DATE_TRUNC('month', o.order_ts)::DATE AS sales_month,
        COUNT(DISTINCT o.order_id) AS total_orders,
        ROUND(
            SUM(
                oi.quantity * oi.unit_price - oi.discount_amount
            ),
            2
        ) AS sales_amount
    FROM raw.orders o
        JOIN raw.order_items oi ON o.order_id = oi.order_id
    WHERE o.order_status = 'completed'
    GROUP BY 1
),
sales_comparison AS (
    SELECT sales_month,
        total_orders,
        sales_amount,
        LAG(sales_amount) OVER (
            ORDER BY sales_month
        ) AS previous_month
    FROM monthly_sales
)
SELECT sales_month,
    total_orders,
    sales_amount,
    previous_month,
    sales_amount - previous_month AS sales_change,
    ROUND(
        100.0 * (sales_amount - previous_month) / NULLIF(previous_month, 0),
        2
    ) AS growth_pct
FROM sales_comparison
ORDER BY sales_month;