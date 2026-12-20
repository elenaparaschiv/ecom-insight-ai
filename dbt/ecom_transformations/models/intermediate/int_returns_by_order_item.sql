/*
Model:
    int_returns_by_order_item

Purpose:
    Aggregate return transactions to the order-item level
    to prevent duplicate sales amounts when joining returns
    with order items.

Args:
    Model: stg_ecom__returns

Returns:
    order_item_id       - Original order-item identifier
    total_returned_qty  - Total quantity returned
    total_refund_amount - Total refunded amount
    first_return_date   - Earliest return date
    last_return_date    - Most recent return date

Grain:
    One row per order item that has at least one return.
*/

WITH returns AS (

    SELECT
        order_item_id,
        return_quantity,
        refund_amount,
        return_date

    FROM {{ ref('stg_ecom__returns') }}

),

aggregated AS (

    SELECT
        order_item_id,
        SUM(return_quantity) AS total_returned_qty,
        SUM(refund_amount) AS total_refund_amount,
        MIN(return_date) AS first_return_date,
        MAX(return_date) AS last_return_date

    FROM returns

    GROUP BY order_item_id

)

SELECT
    order_item_id,
    total_returned_qty,
    total_refund_amount,
    first_return_date,
    last_return_date

FROM aggregated