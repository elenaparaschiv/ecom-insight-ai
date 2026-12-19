/*
Model:
    stg_ecom__campaigns

Purpose:
    Standardize marketing campaign information.

Args:
    Source: ecom.campaigns

Returns:
    campaign_id   - Unique campaign identifier
    campaign_name - Marketing campaign name
    channel       - Marketing channel
    start_date    - Campaign start date
    end_date      - Campaign end date
    spend         - Total campaign spending

Grain:
    One row per marketing campaign.
*/

SELECT
    campaign_id,
    TRIM(campaign_name) AS campaign_name,
    TRIM(channel) AS channel,
    start_date,
    end_date,
    spend

FROM {{ source('ecom', 'campaigns') }}