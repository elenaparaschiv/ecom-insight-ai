/*
Model:
    time_spine

Purpose:
    Generate a continuous daily calendar for MetricFlow.

Args:
    Start date: 2025-01-01
    End date: 2030-12-31

Returns:
    date_day - One calendar date per row

Grain:
    One row per calendar day.
*/

{{ config(materialized='table') }}

SELECT
    CAST(date_day AS DATE) AS date_day
FROM generate_series(
    DATE '2025-09-01',
    DATE '2026-12-31',
    INTERVAL 1 DAY
) AS dates(date_day)