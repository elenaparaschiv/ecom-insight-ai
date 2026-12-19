/*
Model:
    stg_ecom__orders

Purpose:
    Standardize raw e-commerce order data.

Args:
    Source: ecom.orders

Returns:
    order_id       - Unique order identifier
    customer_id    - Customer identifier
    order_ts       - Order timestamp
    order_date     - Order date
    country        - Country code
    channel        - Sales acquisition channel
    order_status   - Order status
    campaign_id    - Optional marketing campaign

Grain:
    One row per order.
*/
SELECT
    order_id,
    customer_id,
    order_ts,
    CAST(order_ts AS DATE) AS order_date,
    UPPER(TRIM(country)) AS country,
    TRIM(channel) AS channel,
    LOWER(TRIM(order_status)) AS order_status,
    campaign_id
FROM {{ source('ecom', 'orders') }}