/*
 Purpose:
 Analyze sales performance by marketing channel.
 
 Args:
 None. Uses all completed orders.
 
 Returns:
 channel             - Marketing channel
 total_orders        - Number of completed orders
 sales_amount        - Sales after discounts, before refunds
 average_order_value - Average sales amount per order
 
 Grain:
 One row per marketing channel.
 */
SELECT o.channel,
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
GROUP BY o.channel
ORDER BY sales_amount DESC;