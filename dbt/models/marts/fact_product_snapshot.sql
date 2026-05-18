-- Untuk Product Analysis

WITH product_base AS (
    SELECT *
    FROM {{ ref('int_product_base') }}
    WHERE is_active = TRUE
),

date_dim AS (
    SELECT date_id, full_date
    FROM {{ ref('dim_date') }}
)

SELECT
    {{ dbt_utils.generate_surrogate_key(['p.product_id', 'dd.date_id']) }} AS fact_id,

    p.product_id,
    p.brand_id,
    p.default_category_id AS category_id,
    dd.date_id,
    p.avg_rating,
    p.total_reviews,
    p.total_recommended,
    p.total_repurchase_yes,
    p.total_repurchase_no,
    p.total_repurchase_maybe,
    p.avg_star_effectiveness,
    p.avg_star_packaging,
    p.avg_star_texture,
    p.avg_star_value_for_money,

    NOW() AS refreshed_at

FROM product_base p

LEFT JOIN date_dim dd
    ON dd.full_date = p.review_last_updated_at::DATE