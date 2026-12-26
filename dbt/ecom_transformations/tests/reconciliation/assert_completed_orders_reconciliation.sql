/*
Purpose:
    Validate completed-order reconciliation between
    fct_orders and fct_daily_sales.

    Ensures that the number of completed orders in the
    order-level fact table equals the sum of completed
    orders in the daily sales fact table.

Args:
    Models:
        fct_orders
        fct_daily_sales

Returns:
    One row containing both order counts and their difference
    when the counts do not match.

    Zero rows when completed-order counts reconcile.

Grain:
    One row for the complete dataset.
*/

WITH completed_orders AS (
    SELECT
        COUNT(*) AS completed_order_count
    FROM {{ ref('fct_orders') }}
    WHERE order_status = 'completed'
),

daily_orders AS (
    SELECT
        SUM(total_orders) AS daily_completed_orders
    FROM {{ ref('fct_daily_sales') }}
),

reconciliation AS (
    SELECT
        c.completed_order_count,
        d.daily_completed_orders,

        c.completed_order_count - d.daily_completed_orders
            AS order_difference

    FROM completed_orders c
    CROSS JOIN daily_orders d
)

SELECT *
FROM reconciliation
WHERE order_difference <> 0