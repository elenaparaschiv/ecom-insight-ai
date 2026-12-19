/*
 Purpose:
 Analyze sales performance by product category.
 
 Args:
 None. Uses all completed orders.
 
 Returns:
 category     - Product category
 total_orders - Number of distinct completed orders
 units_sold   - Total units sold
 sales_amount - Sales after discounts, before refunds
 gross_profit - Sales minus estimated product cost,
 before refunds and other expenses
 
 Grain:
 One row per product category.
 */
SELECT p.category,
    COUNT(DISTINCT o.order_id) AS total_orders,
    SUM(oi.quantity) AS units_sold,
    ROUND(
        SUM(oi.quantity * oi.unit_price - oi.discount_amount),
        2
    ) AS sales_amount,
    ROUND(
        SUM(
            oi.quantity * oi.unit_price - oi.discount_amount - oi.quantity * p.unit_cost
        ),
        2
    ) AS gross_profit
FROM raw.orders o
    JOIN raw.order_items oi ON o.order_id = oi.order_id
    JOIN raw.products p ON oi.product_id = p.product_id
WHERE o.order_status = 'completed'
GROUP BY p.category
ORDER BY sales_amount DESC;