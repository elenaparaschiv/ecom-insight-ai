/*
Model:
    dim_campaigns

Purpose:
    Create a business-ready marketing campaign dimension.

Args:
    Model: stg_ecom__campaigns

Returns:
    campaign_id   - Unique campaign identifier
    campaign_name - Campaign name
    channel       - Marketing channel
    start_date    - Campaign start date
    end_date      - Campaign end date
    spend         - Total campaign spending

Grain:
    One row per marketing campaign.
*/

SELECT
    campaign_id,
    campaign_name,
    channel,
    start_date,
    end_date,
    spend

FROM {{ ref('stg_ecom__campaigns') }}