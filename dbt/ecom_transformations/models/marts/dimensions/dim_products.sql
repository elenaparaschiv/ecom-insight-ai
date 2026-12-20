/*
Model:
    dim_products

Purpose:
    Create a business-ready product dimension
    containing product attributes and pricing information.

Args:
    Model:
        stg_ecom__products

Returns:
    product_id   - Unique product identifier
    product_name - Product name
    category     - Product category
    list_price   - Product list price
    unit_cost    - Product acquisition cost

Grain:
    One row per product.

Notes:
    Product prices and costs represent the current
    values available in the source table.

    Historical price changes are not tracked yet.
*/

WITH products AS (

    SELECT
        product_id,
        product_name,
        category,
        list_price,
        unit_cost

    FROM {{ ref('stg_ecom__products') }}

)

SELECT
    product_id,
    product_name,
    category,
    list_price,
    unit_cost

FROM products