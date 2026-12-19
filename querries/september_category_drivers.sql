/*
 Purpose:
 Identify product categories contributing to the
 revenue change between August and September 2026.
 
 Args:
 Comparison period: August 2026
 Current period: September 2026
 
 Returns:
 category          - Product category
 august_sales      - August revenue before refunds
 september_sales   - September revenue before refunds
 sales_change      - Absolute revenue change
 growth_pct        - Percentage revenue change
 
 Grain:
 One row per product category.
 */
WITH category_sales AS (
    SELECT p.category,
        DATE_TRUNC('month', o.order_ts)::DATE AS sales_month,
        SUM(
            oi.quantity * oi.unit_price - oi.discount_amount
        ) AS sales_amount
    FROM raw.orders o
        JOIN raw.order_items oi ON o.order_id = oi.order_id
        JOIN raw.products p ON oi.product_id = p.product_id
    WHERE o.order_status = 'completed'
        AND o.order_ts >= '2026-08-01'
        AND o.order_ts < '2026-10-01'
    GROUP BY 1,
        2
),
comparison AS (
    SELECT category,
        SUM(
            CASE
                WHEN sales_month = DATE '2026-08-01' THEN sales_amount
                ELSE 0
            END
        ) AS august_sales,
        SUM(
            CASE
                WHEN sales_month = DATE '2026-09-01' THEN sales_amount
                ELSE 0
            END
        ) AS september_sales
    FROM category_sales
    GROUP BY category
)
SELECT category,
    ROUND(august_sales, 2) AS august_sales,
    ROUND(september_sales, 2) AS september_sales,
    ROUND(
        september_sales - august_sales,
        2
    ) AS sales_change,
    ROUND(
        100.0 * (september_sales - august_sales) / NULLIF(august_sales, 0),
        2
    ) AS growth_pct
FROM comparison
ORDER BY sales_change ASC;