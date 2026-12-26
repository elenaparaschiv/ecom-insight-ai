/*
Purpose:
    Validate refund reconciliation between return transactions
    and order-level financial records.

    Ensures that total refund amounts recorded in fct_returns
    match the refunds attributed to orders in fct_orders.

Args:
    Models:
        fct_returns
        fct_orders

Returns:
    One row containing refund totals and their difference
    when the absolute difference exceeds 0.01.

    Zero rows when refunds reconcile.

Grain:
    One row for the complete dataset.
*/

WITH return_totals AS (
    SELECT
        SUM(refund_amount) AS total_return_refunds
    FROM {{ ref('fct_returns') }}
),

order_totals AS (
    SELECT
        SUM(refunds) AS total_order_refunds
    FROM {{ ref('fct_orders') }}
),

reconciliation AS (
    SELECT
        r.total_return_refunds,
        o.total_order_refunds,
        r.total_return_refunds - o.total_order_refunds
            AS refund_difference
    FROM return_totals r
    CROSS JOIN order_totals o
)

SELECT *
FROM reconciliation
WHERE ABS(refund_difference) > 0.01