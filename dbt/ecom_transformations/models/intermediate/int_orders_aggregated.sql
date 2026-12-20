/*
Model:
    int_orders_aggregated

Purpose:
    Aggregate order-item financial metrics to the order level.

Args:
    Model:
        int_order_items_enriched

Returns:
    order_id               - Unique order identifier
    customer_id            - Customer identifier
    order_date             - Order date
    order_status           - Order status
    country                - Country
    channel                - Sales channel
    campaign_id            - Associated campaign
    total_items            - Number of order lines
    total_units            - Number of purchased units
    gross_sales            - Total sales before discounts
    discounts              - Total discounts
    sales_amount           - Sales after discounts
    refunds                - Total refunded amount for completed orders
    net_revenue            - Sales after discounts and refunds
    estimated_cogs         - Estimated product costs
    estimated_gross_profit - Estimated gross profit

Grain:
    One row per order.

Notes:
    All orders are retained, including cancelled and failed orders.
    Financial metrics are calculated for completed orders only.
    Refunds are attributed to the original order date.
*/

WITH order_items AS (

    SELECT *
    FROM {{ ref('int_order_items_enriched') }}

)

SELECT
    order_id,
    customer_id,
    order_date,
    order_status,
    country,
    channel,
    campaign_id,

    COUNT(*) AS total_items,
    SUM(quantity) AS total_units,

    SUM(gross_sales) AS gross_sales,

    SUM(
        CASE
            WHEN order_status = 'completed'
            THEN discount_amount
            ELSE 0
        END
    ) AS discounts,

    SUM(sales_amount) AS sales_amount,

    SUM(
        CASE
            WHEN order_status = 'completed'
            THEN refund_amount
            ELSE 0
        END
    ) AS refunds,

    SUM(net_revenue) AS net_revenue,
    SUM(estimated_cogs) AS estimated_cogs,
    SUM(estimated_gross_profit) AS estimated_gross_profit

FROM order_items

GROUP BY
    order_id,
    customer_id,
    order_date,
    order_status,
    country,
    channel,
    campaign_id