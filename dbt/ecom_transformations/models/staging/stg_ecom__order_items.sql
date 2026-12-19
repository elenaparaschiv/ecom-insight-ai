/*
Model:
    stg_ecom__order_items

Purpose:
    Standardize individual order lines.

Args:
    Source: ecom.order_items

Returns:
    order_item_id   - Unique order line identifier
    order_id        - Parent order identifier
    product_id      - Product identifier
    quantity        - Number of units purchased
    unit_price      - Price per unit
    discount_amount - Discount applied to the order line

Grain:
    One row per order item.
*/

SELECT
    order_item_id,
    order_id,
    product_id,
    quantity,
    unit_price,
    discount_amount

FROM {{ source('ecom', 'order_items') }}