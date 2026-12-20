/*
Test:
    assert_valid_refund_amounts

Purpose:
    Ensure the total refund amount for an order item
    does not exceed its original discounted sales amount.

Args:
    Models:
        stg_ecom__returns
        stg_ecom__order_items

Returns:
    order_item_id       - Order item identifier
    total_refund_amount - Total amount refunded
    original_amount     - Original discounted sales amount

Grain:
    One row per order item with invalid refunds.

Expected:
    Zero rows.
*/

WITH refunds AS (

    SELECT
        order_item_id,
        SUM(refund_amount) AS total_refund_amount

    FROM {{ ref('stg_ecom__returns') }}

    GROUP BY order_item_id

),

order_items AS (

    SELECT
        order_item_id,
        quantity * unit_price - discount_amount AS original_amount

    FROM {{ ref('stg_ecom__order_items') }}

)

SELECT
    r.order_item_id,
    r.total_refund_amount,
    oi.original_amount

FROM refunds AS r

LEFT JOIN order_items AS oi
    ON r.order_item_id = oi.order_item_id

WHERE
    r.total_refund_amount < 0
    OR r.total_refund_amount > oi.original_amount
    OR r.total_refund_amount IS NULL
    OR oi.order_item_id IS NULL
    OR oi.original_amount IS NULL