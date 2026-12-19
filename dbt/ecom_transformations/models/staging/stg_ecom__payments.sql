/*
Model:
    stg_ecom__payments

Purpose:
    Standardize payment transaction data.

Args:
    Source: ecom.payments

Returns:
    payment_id     - Unique payment identifier
    order_id       - Associated order
    payment_ts     - Payment timestamp
    payment_date   - Payment date
    amount         - Payment amount
    payment_status - Payment transaction status

Grain:
    One row per payment transaction.
*/

SELECT
    payment_id,
    order_id,
    payment_ts,
    CAST(payment_ts AS DATE) AS payment_date,
    amount,
    LOWER(TRIM(payment_status)) AS payment_status

FROM {{ source('ecom', 'payments') }}