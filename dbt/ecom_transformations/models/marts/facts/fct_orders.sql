/*
Model:
    fct_orders

Purpose:
    Create an order-level fact table containing
    aggregated financial and operational metrics.

Args:
    Model: int_orders_aggregated

Returns:
    order_id               - Unique order identifier
    customer_id            - Customer identifier
    order_date             - Order date
    order_status           - Order status
    country                - Order country
    channel                - Sales channel
    campaign_id            - Associated campaign
    total_items            - Number of order lines
    total_units            - Purchased units
    gross_sales            - Gross sales
    discounts              - Discounts for completed orders
    sales_amount           - Sales after discounts
    refunds                - Refunds for completed orders
    net_revenue            - Net revenue
    estimated_cogs         - Estimated product costs
    estimated_gross_profit - Estimated gross profit

Grain:
    One row per order.
*/

SELECT
    order_id,
    customer_id,
    order_date,
    order_status,
    country,
    channel,
    campaign_id,
    total_items,
    total_units,
    gross_sales,
    discounts,
    sales_amount,
    refunds,
    net_revenue,
    estimated_cogs,
    estimated_gross_profit

FROM {{ ref('int_orders_aggregated') }}