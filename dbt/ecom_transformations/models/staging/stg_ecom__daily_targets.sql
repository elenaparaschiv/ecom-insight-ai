/*
Model:
    stg_ecom__daily_targets

Purpose:
    Standardize daily business sales targets.

Args:
    Source: ecom.daily_targets

Returns:
    target_date      - Calendar date
    target_orders    - Expected number of orders
    target_net_sales - Expected net sales amount

Grain:
    One row per calendar date.
*/

SELECT
    target_date,
    target_orders,
    target_net_sales
FROM {{ source('ecom', 'daily_targets') }}