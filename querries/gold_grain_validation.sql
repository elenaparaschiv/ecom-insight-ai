/*
 Query:
 gold_grain_validation.sql
 
 Purpose:
 Validate the expected row counts and unique keys
 of all seven Gold models.
 
 Args:
 Silver staging and intermediate models.
 Gold dimension and fact tables.
 
 Returns:
 model_name     - Gold model name
 expected_rows  - Expected number of rows
 actual_rows    - Actual number of rows
 unique_keys    - Number of distinct primary keys
 status         - PASS or FAIL
 
 Grain:
 One row per Gold model.
 */
WITH validations AS (
    SELECT 'dim_customers' AS model_name,
        (
            SELECT COUNT(*)
            FROM main_staging.stg_ecom__customers
        ) AS expected_rows,
        COUNT(*) AS actual_rows,
        COUNT(DISTINCT customer_id) AS unique_keys
    FROM main_marts.dim_customers
    UNION ALL
    SELECT 'dim_products',
        (
            SELECT COUNT(*)
            FROM main_staging.stg_ecom__products
        ),
        COUNT(*),
        COUNT(DISTINCT product_id)
    FROM main_marts.dim_products
    UNION ALL
    SELECT 'dim_campaigns',
        (
            SELECT COUNT(*)
            FROM main_staging.stg_ecom__campaigns
        ),
        COUNT(*),
        COUNT(DISTINCT campaign_id)
    FROM main_marts.dim_campaigns
    UNION ALL
    SELECT 'fct_order_items',
        (
            SELECT COUNT(*)
            FROM main_intermediate.int_order_items_enriched
        ),
        COUNT(*),
        COUNT(DISTINCT order_item_id)
    FROM main_marts.fct_order_items
    UNION ALL
    SELECT 'fct_orders',
        (
            SELECT COUNT(*)
            FROM main_intermediate.int_orders_aggregated
        ),
        COUNT(*),
        COUNT(DISTINCT order_id)
    FROM main_marts.fct_orders
    UNION ALL
    SELECT 'fct_returns',
        (
            SELECT COUNT(*)
            FROM main_staging.stg_ecom__returns
        ),
        COUNT(*),
        COUNT(DISTINCT return_id)
    FROM main_marts.fct_returns
    UNION ALL
    SELECT 'fct_daily_sales',
        (
            SELECT COUNT(*)
            FROM main_staging.stg_ecom__daily_targets
        ),
        COUNT(*),
        COUNT(DISTINCT sales_date)
    FROM main_marts.fct_daily_sales
)
SELECT model_name,
    expected_rows,
    actual_rows,
    unique_keys,
    CASE
        WHEN expected_rows = actual_rows
        AND actual_rows = unique_keys THEN 'PASS'
        ELSE 'FAIL'
    END AS status
FROM validations
ORDER BY model_name;