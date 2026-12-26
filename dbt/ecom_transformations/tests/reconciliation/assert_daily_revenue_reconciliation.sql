/*
Purpose:
    Validate net revenue reconciliation between
    fct_orders and fct_daily_sales.

    Ensures that total order-level net revenue equals
    total daily aggregated net revenue.

Args:
    Models:
        fct_orders
        fct_daily_sales

Returns:
    One row containing revenue totals and their difference
    when the absolute difference exceeds 0.01.

    Zero rows when revenue reconciles.

Grain:
    One row for the complete dataset.
*/

WITH order_revenue AS (
    SELECT
        SUM(net_revenue) AS total_net_revenue
    FROM {{ ref('fct_orders') }}
),

daily_revenue AS (
    SELECT
        SUM(net_revenue) AS total_daily_net_revenue
    FROM {{ ref('fct_daily_sales') }}
),

reconciliation AS (
    SELECT
        o.total_net_revenue AS order_net_revenue,
        d.total_daily_net_revenue AS daily_net_revenue,

        o.total_net_revenue - d.total_daily_net_revenue
            AS revenue_difference

    FROM order_revenue o
    CROSS JOIN daily_revenue d
)

SELECT *
FROM reconciliation
WHERE ABS(revenue_difference) > 0.01