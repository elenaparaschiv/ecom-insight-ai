/*
 Query:
 intermediate_grain_validation.sql
 
 Purpose:
 Validate the expected grain of intermediate models
 and confirm that joins have not duplicated records.
 
 Args:
 Staging and intermediate DuckDB models.
 
 Returns:
 model_name     - Intermediate model name
 expected_rows  - Expected number of records
 actual_rows    - Actual number of records
 difference     - Actual minus expected rows
 status         - PASS or FAIL
 
 Grain:
 One row per intermediate model validation.
 */
WITH validations AS (
    SELECT 'int_returns_by_order_item' AS model_name,
        (
            SELECT COUNT(DISTINCT order_item_id)
            FROM main_staging.stg_ecom__returns
        ) AS expected_rows,
        (
            SELECT COUNT(*)
            FROM main_intermediate.int_returns_by_order_item
        ) AS actual_rows
    UNION ALL
    SELECT 'int_order_items_enriched',
        (
            SELECT COUNT(*)
            FROM main_staging.stg_ecom__order_items
        ),
        (
            SELECT COUNT(*)
            FROM main_intermediate.int_order_items_enriched
        )
    UNION ALL
    SELECT 'int_orders_aggregated',
        (
            SELECT COUNT(*)
            FROM main_staging.stg_ecom__orders
        ),
        (
            SELECT COUNT(*)
            FROM main_intermediate.int_orders_aggregated
        )
)
SELECT model_name,
    expected_rows,
    actual_rows,
    actual_rows - expected_rows AS difference,
    CASE
        WHEN actual_rows = expected_rows THEN 'PASS'
        ELSE 'FAIL'
    END AS status
FROM validations
ORDER BY model_name;