/*
Purpose:
    Validate financial reconciliation between fct_orders
    and fct_order_items.

    Ensures that item-level financial amounts aggregate
    to the same totals as the order-level fact table.

    Validates:
        - Gross sales
        - Sales amount
        - Net revenue
        - Estimated COGS
        - Estimated gross profit

Args:
    Models:
        fct_orders
        fct_order_items

Returns:
    One row containing financial differences when any
    difference exceeds 0.01.

    Zero rows when all financial totals reconcile.

Grain:
    One row for the complete dataset.
*/

WITH order_totals AS (
    SELECT
        SUM(gross_sales) AS gross_sales,
        SUM(sales_amount) AS sales_amount,
        SUM(net_revenue) AS net_revenue,
        SUM(estimated_cogs) AS estimated_cogs,
        SUM(estimated_gross_profit) AS estimated_gross_profit
    FROM {{ ref('fct_orders') }}
),

item_totals AS (
    SELECT
        SUM(gross_sales) AS gross_sales,
        SUM(sales_amount) AS sales_amount,
        SUM(net_revenue) AS net_revenue,
        SUM(estimated_cogs) AS estimated_cogs,
        SUM(estimated_gross_profit) AS estimated_gross_profit
    FROM {{ ref('fct_order_items') }}
),

reconciliation AS (
    SELECT
        o.gross_sales - i.gross_sales AS gross_sales_difference,
        o.sales_amount - i.sales_amount AS sales_amount_difference,
        o.net_revenue - i.net_revenue AS net_revenue_difference,
        o.estimated_cogs - i.estimated_cogs AS cogs_difference,
        o.estimated_gross_profit - i.estimated_gross_profit
            AS gross_profit_difference
    FROM order_totals o
    CROSS JOIN item_totals i
)

SELECT *
FROM reconciliation
WHERE
    ABS(gross_sales_difference) > 0.01
    OR ABS(sales_amount_difference) > 0.01
    OR ABS(net_revenue_difference) > 0.01
    OR ABS(cogs_difference) > 0.01
    OR ABS(gross_profit_difference) > 0.01