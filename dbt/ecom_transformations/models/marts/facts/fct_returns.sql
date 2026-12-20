/*
Model:
    fct_returns

Purpose:
    Create a return-level fact table containing
    return transactions and their original order context.

Args:
    Models:
        stg_ecom__returns
        stg_ecom__order_items
        stg_ecom__orders

Returns:
    return_id       - Unique return identifier
    order_item_id   - Returned order item
    order_id        - Original order identifier
    customer_id     - Customer identifier
    product_id      - Returned product
    order_date      - Original purchase date
    return_date     - Return transaction date
    return_quantity - Returned units
    refund_amount   - Refund amount
    return_reason   - Reason for return
    country         - Order country
    channel         - Order channel
    order_status    - Original order status

Grain:
    One row per return transaction.

Notes:
    Refund amounts are stored at the return-event grain.
    Aggregate before joining to order-item financial metrics.
*/

SELECT
    r.return_id,
    r.order_item_id,
    oi.order_id,
    o.customer_id,
    oi.product_id,
    o.order_date,
    r.return_date,
    r.return_quantity,
    r.refund_amount,
    r.return_reason,
    o.country,
    o.channel,
    o.order_status

FROM {{ ref('stg_ecom__returns') }} AS r

INNER JOIN {{ ref('stg_ecom__order_items') }} AS oi
    ON r.order_item_id = oi.order_item_id

INNER JOIN {{ ref('stg_ecom__orders') }} AS o
    ON oi.order_id = o.order_id