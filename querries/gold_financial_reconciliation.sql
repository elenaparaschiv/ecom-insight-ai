/*
 Query:
 gold_financial_reconciliation.sql
 
 Purpose:
 Validate that Gold fact tables preserve financial
 metrics calculated in the Silver intermediate layer.
 
 Args:
 Silver:
 main_intermediate.int_orders_aggregated
 
 Gold:
 main_marts.fct_orders
 main_marts.fct_daily_sales
 
 Returns:
 check_name     - Name of the reconciliation check
 expected_value - Financial amount from the reference model
 actual_value   - Financial amount from the Gold model
 difference     - Actual minus expected
 status         - PASS or FAIL
 
 Grain:
 One row per financial reconciliation check.
 
 Expected:
 All checks return PASS with difference = 0.
 
 Notes:
 Only completed orders contribute to financial metrics.
 Refunds are attributed to the original order date.
 */
WITH silver AS (
    SELECT SUM(sales_amount) AS sales_amount,
        SUM(refunds) AS refunds,
        SUM(net_revenue) AS net_revenue,
        SUM(estimated_cogs) AS estimated_cogs,
        SUM(estimated_gross_profit) AS gross_profit
    FROM main_intermediate.int_orders_aggregated
),
gold_orders AS (
    SELECT SUM(sales_amount) AS sales_amount,
        SUM(refunds) AS refunds,
        SUM(net_revenue) AS net_revenue,
        SUM(estimated_cogs) AS estimated_cogs,
        SUM(estimated_gross_profit) AS gross_profit
    FROM main_marts.fct_orders
),
gold_daily AS (
    SELECT SUM(sales_amount) AS sales_amount,
        SUM(refunds) AS refunds,
        SUM(net_revenue) AS net_revenue,
        SUM(estimated_cogs) AS estimated_cogs,
        SUM(estimated_gross_profit) AS gross_profit
    FROM main_marts.fct_daily_sales
),
checks AS (
    SELECT 'sales_silver_vs_gold_orders' AS check_name,
        (
            SELECT sales_amount
            FROM silver
        ) AS expected_value,
        (
            SELECT sales_amount
            FROM gold_orders
        ) AS actual_value
    UNION ALL
    SELECT 'refunds_silver_vs_gold_orders',
        (
            SELECT refunds
            FROM silver
        ),
        (
            SELECT refunds
            FROM gold_orders
        )
    UNION ALL
    SELECT 'net_revenue_silver_vs_gold_orders',
        (
            SELECT net_revenue
            FROM silver
        ),
        (
            SELECT net_revenue
            FROM gold_orders
        )
    UNION ALL
    SELECT 'cogs_silver_vs_gold_orders',
        (
            SELECT estimated_cogs
            FROM silver
        ),
        (
            SELECT estimated_cogs
            FROM gold_orders
        )
    UNION ALL
    SELECT 'profit_silver_vs_gold_orders',
        (
            SELECT gross_profit
            FROM silver
        ),
        (
            SELECT gross_profit
            FROM gold_orders
        )
    UNION ALL
    SELECT 'sales_gold_orders_vs_daily',
        (
            SELECT sales_amount
            FROM gold_orders
        ),
        (
            SELECT sales_amount
            FROM gold_daily
        )
    UNION ALL
    SELECT 'refunds_gold_orders_vs_daily',
        (
            SELECT refunds
            FROM gold_orders
        ),
        (
            SELECT refunds
            FROM gold_daily
        )
    UNION ALL
    SELECT 'net_revenue_gold_orders_vs_daily',
        (
            SELECT net_revenue
            FROM gold_orders
        ),
        (
            SELECT net_revenue
            FROM gold_daily
        )
    UNION ALL
    SELECT 'profit_gold_orders_vs_daily',
        (
            SELECT gross_profit
            FROM gold_orders
        ),
        (
            SELECT gross_profit
            FROM gold_daily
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