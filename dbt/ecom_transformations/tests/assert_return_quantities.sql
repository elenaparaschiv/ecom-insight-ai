/*
Test:
    assert_return_quantities

Purpose:
    Ensure the total returned quantity for an order item
    does not exceed the quantity originally purchased.

Args:
    Models:
        stg_ecom__returns
        stg_ecom__order_items

Returns:
    order_item_id      - Order item identifier
    returned_quantity  - Total returned units
    ordered_quantity   - Originally purchased units

Grain:
    One row per order item with invalid return quantities.

Expected:
    Zero rows.
*/

WITH returns AS (

    SELECT
        order_item_id,
        SUM(return_quantity) AS returned_quantity

    FROM {{ ref('stg_ecom__returns') }}

    GROUP BY order_item_id

),

order_items AS (

    SELECT
        order_item_id,
        quantity AS ordered_quantity

    FROM {{ ref('stg_ecom__order_items') }}

)

SELECT
    r.order_item_id,
    r.returned_quantity,
    oi.ordered_quantity

FROM returns AS r

LEFT JOIN order_items AS oi
    ON r.order_item_id = oi.order_item_id

WHERE
    r.returned_quantity <= 0
    OR r.returned_quantity > oi.ordered_quantity
    OR r.returned_quantity IS NULL
    OR oi.order_item_id IS NULL