/*
 Purpose:
 Validate uniqueness, referential integrity,
 and basic financial data quality.
 
 Args:
 None.
 
 Returns:
 check_name     - Name of the validation
 invalid_records - Number of failing records
 
 Grain:
 One row per data quality check.
 
 Expected result:
 All invalid_records should equal 0.
 */
SELECT 'duplicate_order_ids' AS check_name,
    COUNT(*) AS invalid_records
FROM (
        SELECT order_id
        FROM raw.orders
        GROUP BY order_id
        HAVING COUNT(*) > 1
    )
UNION ALL
SELECT 'duplicate_order_item_ids',
    COUNT(*)
FROM (
        SELECT order_item_id
        FROM raw.order_items
        GROUP BY order_item_id
        HAVING COUNT(*) > 1
    )
UNION ALL
SELECT 'orders_without_customers',
    COUNT(*)
FROM raw.orders o
    LEFT JOIN raw.customers c ON o.customer_id = c.customer_id
WHERE c.customer_id IS NULL
UNION ALL
SELECT 'order_items_without_orders',
    COUNT(*)
FROM raw.order_items oi
    LEFT JOIN raw.orders o ON oi.order_id = o.order_id
WHERE o.order_id IS NULL
UNION ALL
SELECT 'order_items_without_products',
    COUNT(*)
FROM raw.order_items oi
    LEFT JOIN raw.products p ON oi.product_id = p.product_id
WHERE p.product_id IS NULL
UNION ALL
SELECT 'payments_without_orders',
    COUNT(*)
FROM raw.payments p
    LEFT JOIN raw.orders o ON p.order_id = o.order_id
WHERE o.order_id IS NULL
UNION ALL
SELECT 'returns_without_order_items',
    COUNT(*)
FROM raw.returns r
    LEFT JOIN raw.order_items oi ON r.order_item_id = oi.order_item_id
WHERE oi.order_item_id IS NULL
UNION ALL
SELECT 'invalid_order_item_values',
    COUNT(*)
FROM raw.order_items
WHERE quantity <= 0
    OR unit_price < 0
    OR discount_amount < 0
    OR discount_amount > quantity * unit_price
    OR quantity IS NULL
    OR unit_price IS NULL
    OR discount_amount IS NULL
UNION ALL
SELECT 'invalid_return_quantities',
    COUNT(*)
FROM (
        SELECT oi.order_item_id,
            oi.quantity,
            SUM(r.return_quantity) AS returned_quantity
        FROM raw.order_items oi
            JOIN raw.returns r ON oi.order_item_id = r.order_item_id
        GROUP BY oi.order_item_id,
            oi.quantity
        HAVING SUM(r.return_quantity) > oi.quantity
            OR SUM(r.return_quantity) <= 0
    )
ORDER BY check_name;