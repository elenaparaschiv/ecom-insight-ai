/*
Model:
    fct_order_items

Purpose:
    Create a business-ready order-item fact table
    containing sales, refunds and profitability metrics.

Args:
    Model: int_order_items_enriched

Returns:
    order_item_id          - Unique order-item identifier
    order_id               - Parent order identifier
    customer_id            - Customer identifier
    product_id             - Product identifier
    order_date             - Original order date
    order_status           - Order status
    country                - Order country
    channel                - Order sales channel
    campaign_id            - Associated campaign
    category               - Product category
    quantity               - Purchased quantity
    unit_price             - Transaction unit price
    discount_amount        - Original order-line discount
    returned_quantity      - Returned units
    refund_amount          - Refund amount
    gross_sales            - Sales before discounts
    sales_amount           - Sales after discounts
    net_revenue            - Sales after discounts and refunds
    estimated_cogs         - Estimated cost of goods sold
    estimated_gross_profit - Estimated gross profit

Grain:
    One row per order item.

Notes:
    Financial metrics include completed orders only.
    Cancelled and failed orders are retained with zero
    sales, revenue and profit metrics.
*/

SELECT
    order_item_id,
    order_id,
    customer_id,
    product_id,
    order_date,
    order_status,
    country,
    channel,
    campaign_id,
    category,
    quantity,
    unit_price,
    discount_amount,
    returned_quantity,
    refund_amount,
    gross_sales,
    sales_amount,
    net_revenue,
    estimated_cogs,
    estimated_gross_profit

FROM {{ ref('int_order_items_enriched') }}