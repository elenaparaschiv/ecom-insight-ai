/*
Model:
    stg_ecom__returns

Purpose:
    Standardize product returns and refunds.

Args:
    Source: ecom.returns

Returns:
    return_id       - Unique return identifier
    order_item_id   - Associated order item
    return_date     - Date of return
    return_quantity - Number of units returned
    refund_amount   - Amount refunded
    return_reason   - Reason for return

Grain:
    One row per return record.
*/

SELECT
    return_id,
    order_item_id,
    return_date,
    return_quantity,
    refund_amount,
   LOWER(TRIM(return_reason)) AS return_reason

FROM {{ source('ecom', 'returns') }}