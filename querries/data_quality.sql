/*
Query:
    data_quality.sql

Purpose:
    Check raw key uniqueness, referential integrity, quantities, and monetary bounds.

Args:
    All raw rows.

Returns:
    check_name, invalid_records.

Grain:
    One row per validation check.

Notes:
    These nine checks are the initial suite; null-key and payment reconciliation checks come later.
*/

WITH checks AS (
 SELECT 'duplicate_order_ids' AS check_name, COUNT(*) AS invalid_records FROM (
  SELECT order_id FROM raw.orders GROUP BY 1 HAVING COUNT(*)>1
 )
 UNION ALL SELECT 'duplicate_order_item_ids', COUNT(*) FROM (
  SELECT order_item_id FROM raw.order_items GROUP BY 1 HAVING COUNT(*)>1
 )
 UNION ALL SELECT 'orders_without_customers', COUNT(*) FROM raw.orders o
 LEFT JOIN raw.customers c ON o.customer_id=c.customer_id WHERE c.customer_id IS NULL
 UNION ALL SELECT 'order_items_without_orders', COUNT(*) FROM raw.order_items i
 LEFT JOIN raw.orders o ON i.order_id=o.order_id WHERE o.order_id IS NULL
 UNION ALL SELECT 'order_items_without_products', COUNT(*) FROM raw.order_items i
 LEFT JOIN raw.products p ON i.product_id=p.product_id WHERE p.product_id IS NULL
 UNION ALL SELECT 'payments_without_orders', COUNT(*) FROM raw.payments p
 LEFT JOIN raw.orders o ON p.order_id=o.order_id WHERE o.order_id IS NULL
 UNION ALL SELECT 'returns_without_order_items', COUNT(*) FROM raw.returns r
 LEFT JOIN raw.order_items i ON r.order_item_id=i.order_item_id WHERE i.order_item_id IS NULL
 UNION ALL SELECT 'invalid_order_item_values', COUNT(*) FROM raw.order_items
 WHERE quantity IS NULL OR unit_price IS NULL OR discount_amount IS NULL
 OR quantity<=0 OR unit_price<0 OR discount_amount<0 OR discount_amount>quantity*unit_price
 UNION ALL SELECT 'invalid_return_quantities', COUNT(*) FROM (
  SELECT i.order_item_id, i.quantity, SUM(r.return_quantity) AS returned_quantity
  FROM raw.order_items i JOIN raw.returns r ON i.order_item_id=r.order_item_id
  GROUP BY 1,2 HAVING SUM(r.return_quantity)>i.quantity OR SUM(r.return_quantity)<=0
 )
)
SELECT * FROM checks ORDER BY check_name;
