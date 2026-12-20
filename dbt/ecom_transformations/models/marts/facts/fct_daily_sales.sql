/*
Model:
    fct_daily_sales

Purpose:
    Create a daily sales fact table containing
    completed-order financial metrics and business targets.

Args:
    Models:
        fct_orders
        stg_ecom__daily_targets

Returns:
    sales_date             - Reporting date
    total_orders           - Number of completed orders
    total_units            - Purchased units
    gross_sales            - Gross sales
    discounts              - Total discounts
    sales_amount           - Sales after discounts
    refunds                - Refunds attributed to original order date
    net_revenue            - Net revenue
    estimated_cogs         - Estimated product costs
    estimated_gross_profit - Estimated gross profit
    average_order_value    - Sales amount per completed order
    target_orders          - Target order count
    target_net_sales       - Target sales amount
    net_sales_vs_target    - Actual net revenue minus target

Grain:
    One row per reporting date.

Notes:
    Refunds are attributed to the original order date.
    Targets are synthetic and used for analytical practice.
*/

WITH daily_orders AS (

    SELECT
        order_date AS sales_date,

        COUNT(*) AS total_orders,
        SUM(total_units) AS total_units,
        SUM(gross_sales) AS gross_sales,
        SUM(discounts) AS discounts,
        SUM(sales_amount) AS sales_amount,
        SUM(refunds) AS refunds,
        SUM(net_revenue) AS net_revenue,
        SUM(estimated_cogs) AS estimated_cogs,
        SUM(estimated_gross_profit) AS estimated_gross_profit

    FROM {{ ref('fct_orders') }}

    WHERE order_status = 'completed'

    GROUP BY order_date

),

targets AS (

    SELECT
        target_date,
        target_orders,
        target_net_sales

    FROM {{ ref('stg_ecom__daily_targets') }}

)

SELECT
    t.target_date AS sales_date,

    COALESCE(d.total_orders, 0) AS total_orders,
    COALESCE(d.total_units, 0) AS total_units,
    COALESCE(d.gross_sales, 0) AS gross_sales,
    COALESCE(d.discounts, 0) AS discounts,
    COALESCE(d.sales_amount, 0) AS sales_amount,
    COALESCE(d.refunds, 0) AS refunds,
    COALESCE(d.net_revenue, 0) AS net_revenue,
    COALESCE(d.estimated_cogs, 0) AS estimated_cogs,
    COALESCE(d.estimated_gross_profit, 0)
        AS estimated_gross_profit,

    CASE
        WHEN COALESCE(d.total_orders, 0) > 0
        THEN d.sales_amount / d.total_orders
        ELSE NULL
    END AS average_order_value,

    t.target_orders,
    t.target_net_sales,

    COALESCE(d.net_revenue, 0) - t.target_net_sales
        AS net_sales_vs_target

FROM targets AS t

LEFT JOIN daily_orders AS d
    ON t.target_date = d.sales_date