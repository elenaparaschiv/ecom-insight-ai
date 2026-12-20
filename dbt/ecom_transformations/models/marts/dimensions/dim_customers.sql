/*
Model:
    dim_customers

Purpose:
    Create a business-ready customer dimension
    for sales reporting and customer analysis.

Args:
    Model:
        stg_ecom__customers

Returns:
    customer_id         - Unique customer identifier
    signup_date         - Customer registration date
    country             - Customer country
    acquisition_channel - Original customer acquisition channel

Grain:
    One row per customer.
*/

WITH customers AS (

    SELECT
        customer_id,
        signup_date,
        country,
        acquisition_channel

    FROM {{ ref('stg_ecom__customers') }}

)

SELECT
    customer_id,
    signup_date,
    country,
    acquisition_channel

FROM customers