/*
Test:
    assert_positive_order_quantities

Purpose:
    Ensure every order item has a positive quantity.

Args:
    Model: stg_ecom__order_items

Returns:
    order_item_id - Invalid order item
    quantity      - Invalid quantity

Grain:
    One row per invalid order item.

Expected:
    Zero rows.
*/

SELECT
    order_item_id,
    quantity

FROM {{ ref('stg_ecom__order_items') }}

WHERE quantity <= 0
   OR quantity IS NULL