/*
 Purpose:
 Compare August and September 2026 sales performance
 to investigate the September revenue decline.
 
 Args:
 Start date: 2026-08-01
 End date:   2026-10-01 (exclusive)
 
 Returns:
 sales_month         - Month of the sale
 total_orders        - Number of completed orders
 sales_amount        - Sales after discounts, before refunds
 average_order_value - Average sales amount per order
 
 Grain:
 One row per sales month.
 */
SELECT DATE_TRUNC('month', o.order_ts)::DATE AS sales_month,
    COUNT(DISTINCT o.order_id) AS total_orders,
    ROUND(
        SUM(
            oi.quantity * oi.unit_price - oi.discount_amount
        ),
        2
    ) AS sales_amount,
    ROUND(
        SUM(
            oi.quantity * oi.unit_price - oi.discount_amount
        ) / NULLIF(COUNT(DISTINCT o.order_id), 0),
        2
    ) AS average_order_value
FROM raw.orders o
    JOIN raw.order_items oi ON o.order_id = oi.order_id
WHERE o.order_status = 'completed'
    AND o.order_ts >= '2026-08-01'
    AND o.order_ts < '2026-10-01'
GROUP BY 1
ORDER BY sales_month;