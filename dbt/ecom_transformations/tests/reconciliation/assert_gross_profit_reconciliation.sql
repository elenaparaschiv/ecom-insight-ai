/*
Purpose:
    Validate the estimated gross profit calculation
    in the order-level fact table.

    Ensures that:
        Estimated Gross Profit =
        Net Revenue - Estimated COGS

Args:
    Model:
        fct_orders

Returns:
    One row containing calculated and recorded gross profit
    when their absolute difference exceeds 0.01.

    Zero rows when estimated gross profit reconciles.

Grain:
    One row for the complete dataset.
*/

WITH financial_totals AS (
    SELECT
        SUM(net_revenue) AS total_net_revenue,
        SUM(estimated_cogs) AS total_estimated_cogs,
        SUM(estimated_gross_profit) AS total_estimated_gross_profit
    FROM {{ ref('fct_orders') }}
),

reconciliation AS (
    SELECT
        total_net_revenue,
        total_estimated_cogs,
        total_estimated_gross_profit,

        total_net_revenue - total_estimated_cogs
            AS calculated_gross_profit,

        total_estimated_gross_profit
            - (total_net_revenue - total_estimated_cogs)
            AS gross_profit_difference

    FROM financial_totals
)

SELECT *
FROM reconciliation
WHERE ABS(gross_profit_difference) > 0.01