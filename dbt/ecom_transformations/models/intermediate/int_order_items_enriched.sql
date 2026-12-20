/*
Model:
    int_order_items_enriched

Purpose:
    Enrich order items with order and product information,
    then calculate sales, discounts, refunds, product costs,
    net revenue, and estimated gross profit.

Args:
    Models:
        stg_ecom__order_items
        stg_ecom__orders
        stg_ecom__products
        int_returns_by_order_item

Returns:
    order_item_id         - Unique order-item identifier
    order_id              - Parent order identifier
    customer_id           - Customer identifier
    product_id            - Product identifier
    order_date            - Date of order
    order_status          - Order status
    country               - Country
    channel               - Sales channel
    campaign_id           - Associated campaign
    category              - Product category
    quantity              - Purchased quantity
    unit_price            - Unit selling price
    discount_amount       - Discount applied
    returned_quantity     - Total returned quantity
    refund_amount         - Total refunded amount
    gross_sales           - Sales before discounts
    sales_amount          - Sales after discounts
    net_revenue           - Sales after discounts and refunds
    estimated_cogs        - Estimated cost of goods sold
    estimated_gross_profit - Profit after estimated product cost

Grain:
    One row per order item.

Notes:
    Financial metrics include completed orders only.
    Cancelled and failed orders are retained, but their
    financial metrics are set to zero.

    Refunds are attributed to the original order date.
*/

WITH order_items AS (

    SELECT *
    FROM {{ ref('stg_ecom__order_items') }}

),

orders AS (

    SELECT *
    FROM {{ ref('stg_ecom__orders') }}

),

products AS (

    SELECT *
    FROM {{ ref('stg_ecom__products') }}

),

returns AS (

    SELECT *
    FROM {{ ref('int_returns_by_order_item') }}

),

joined AS (

    SELECT
        oi.order_item_id,
        oi.order_id,
        o.customer_id,
        oi.product_id,
        o.order_date,
        o.order_status,
        o.country,
        o.channel,
        o.campaign_id,
        p.category,

        oi.quantity,
        oi.unit_price,
        oi.discount_amount,
        p.unit_cost,

        COALESCE(r.total_returned_qty, 0)
            AS returned_quantity,

        COALESCE(r.total_refund_amount, 0)
            AS refund_amount

    FROM order_items AS oi

    INNER JOIN orders AS o
        ON oi.order_id = o.order_id

    INNER JOIN products AS p
        ON oi.product_id = p.product_id

    LEFT JOIN returns AS r
        ON oi.order_item_id = r.order_item_id

),

calculated AS (

    SELECT
        *,

        CASE
            WHEN order_status = 'completed'
            THEN quantity * unit_price
            ELSE 0
        END AS gross_sales,

        CASE
            WHEN order_status = 'completed'
            THEN quantity * unit_price - discount_amount
            ELSE 0
        END AS sales_amount,

        CASE
            WHEN order_status = 'completed'
            THEN quantity * unit_price
                 - discount_amount
                 - refund_amount
            ELSE 0
        END AS net_revenue,

        CASE
            WHEN order_status = 'completed'
            THEN (quantity - returned_quantity) * unit_cost
            ELSE 0
        END AS estimated_cogs

    FROM joined

)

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

    net_revenue - estimated_cogs AS estimated_gross_profit

FROM calculated