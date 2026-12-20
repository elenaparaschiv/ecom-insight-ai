/*
Test:
    assert_valid_order_discounts

Purpose:
    Ensure discounts are valid and do not exceed
    the original order-line value.

Args:
    Model: stg_ecom__order_items

Returns:
    order_item_id   - Invalid order item identifier
    gross_amount    - Quantity multiplied by unit price
    discount_amount - Applied discount

Grain:
    One row per invalid order item.

Expected:
    Zero rows.
*/

SELECT
    order_item_id,
    quantity * unit_price AS gross_amount,
    discount_amount

FROM {{ ref('stg_ecom__order_items') }}

WHERE discount_amount < 0
   OR discount_amount > quantity * unit_price
   OR discount_amount IS NULL
   OR unit_price IS NULL
   OR unit_price < 0