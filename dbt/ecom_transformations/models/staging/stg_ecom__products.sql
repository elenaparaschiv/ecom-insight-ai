/*
Model:
    stg_ecom__products

Purpose:
    Standardize raw e-commerce product data.

Args:
    Source: ecom.products

Returns:
    product_id   - Unique product identifier
    category     - Product category
    product_name - Product name
    list_price   - Product list price
    unit_cost    - Product acquisition cost

Grain:
    One row per product.
*/

SELECT
    product_id,
    TRIM(category) AS category,
    TRIM(product_name) AS product_name,
    list_price,
    unit_cost

FROM {{ source('ecom', 'products') }}