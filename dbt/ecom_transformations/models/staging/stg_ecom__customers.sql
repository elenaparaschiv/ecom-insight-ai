/*
Model:
    stg_ecom__customers

Purpose:
    Standardize raw e-commerce customer data.

Args:
    Source: ecom.customers

Returns:
    customer_id         - Unique customer identifier
    signup_date         - Customer registration date
    country             - Customer country
    acquisition_channel - Customer acquisition channel

Grain:
    One row per customer.
*/

SELECT
    customer_id,
    signup_date,
    UPPER(TRIM(country)) AS country,
    TRIM(acquisition_channel) AS acquisition_channel

FROM {{ source('ecom', 'customers') }}