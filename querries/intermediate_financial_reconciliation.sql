/*
 Query:
 intermediate_financial_reconciliation.sql
 
 Purpose:
 Validate financial consistency between raw sales data
 and intermediate dbt transformations.
 
 Args:
 Sources:
 raw.orders
 raw.order_items
 raw.returns
 
 Models:
 int_order_items_enriched
 int_orders_aggregated
 
 Returns:
 check_name     - Validation being performed
 expected_value - Expected value from source calculations
 actual_value   - Value from intermediate models
 difference     - Difference between expected and actual
 status         - PASS or FAIL
 
 Grain:
 One row per financial validation check.
 
 Expected:
 All differences equal zero.
 */
WITH raw_sales AS (
    SELECT SUM(
            oi.quantity * oi.unit_price - oi.discount_amount
        ) AS sales_amount
    FROM raw.orders AS o
        JOIN raw.order_items AS oi ON o.order_id = oi.order_id
    WHERE o.order_status = 'completed'
),
raw_refunds AS (
    SELECT SUM(r.refund_amount) AS refund_amount
    FROM raw.returns AS r
        JOIN raw.order_items AS oi ON r.order_item_id = oi.order_item_id
        JOIN raw.orders AS o ON oi.order_id = o.order_id
    WHERE o.order_status = 'completed'
),
intermediate_items AS (
    SELECT SUM(sales_amount) AS sales_amount,
        SUM(
            CASE
                WHEN order_status = 'completed' THEN refund_amount
                ELSE 0
            END
        ) AS refund_amount,
        SUM(net_revenue) AS net_revenue
    FROM main_intermediate.int_order_items_enriched
),
intermediate_orders AS (
    SELECT SUM(sales_amount) AS sales_amount,
        SUM(refunds) AS refund_amount,
        SUM(net_revenue) AS net_revenue
    FROM main_intermediate.int_orders_aggregated
),
checks AS (
    SELECT 'sales_raw_vs_items' AS check_name,
        (
            SELECT sales_amount
            FROM raw_sales
        ) AS expected_value,
        (
            SELECT sales_amount
            FROM intermediate_items
        ) AS actual_value
    UNION ALL
    SELECT 'sales_items_vs_orders',
        (
            SELECT sales_amount
            FROM intermediate_items
        ),
        (
            SELECT sales_amount
            FROM intermediate_orders
        )
    UNION ALL
    SELECT 'refunds_raw_vs_items',
        (
            SELECT refund_amount
            FROM raw_refunds
        ),
        (
            SELECT refund_amount
            FROM intermediate_items
        )
    UNION ALL
    SELECT 'refunds_items_vs_orders',
        (
            SELECT refund_amount
            FROM intermediate_items
        ),
        (
            SELECT refund_amount
            FROM intermediate_orders
        )
    UNION ALL
    SELECT 'net_revenue_items_vs_orders',
        (
            SELECT net_revenue
            FROM intermediate_items
        ),
        (
            SELECT net_revenue
            FROM intermediate_orders
        )
)
SELECT check_name,
    ROUND(expected_value, 2) AS expected_value,
    ROUND(actual_value, 2) AS actual_value,
    ROUND(
        actual_value - expected_value,
        2
    ) AS difference,
    CASE
        WHEN expected_value IS NULL
        OR actual_value IS NULL THEN 'FAIL'
        WHEN ROUND(actual_value - expected_value, 2) = 0 THEN 'PASS'
        ELSE 'FAIL'
    END AS status
FROM checks
ORDER BY check_name;