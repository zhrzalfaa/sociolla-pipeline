
  
    

  create  table "sociolla_dw"."marts"."fact_product__dbt_tmp"
  
  
    as
  
  (
    WITH product_base AS (
    SELECT *
    FROM "sociolla_dw"."intermediate"."int_product_base"
    WHERE is_active = TRUE
),

date_dim AS (
    SELECT date_id, full_date
    FROM "sociolla_dw"."marts"."dim_date"
)

SELECT
    md5(cast(coalesce(cast(p.product_id as TEXT), '_dbt_utils_surrogate_key_null_') || '-' || coalesce(cast(dd.date_id as TEXT), '_dbt_utils_surrogate_key_null_') as TEXT)) AS fact_id,

    -- keys
    p.product_id,
    p.brand_id,
    p.default_category_id                        AS category_id,
    dd.date_id,

    -- review metrics (di fact, bukan dim!)
    p.avg_rating,
    p.total_reviews,
    p.total_recommended,
    p.total_repurchase_yes,
    p.total_repurchase_no,
    p.total_repurchase_maybe,

    -- sub-rating
    p.avg_star_effectiveness,
    p.avg_star_packaging,
    p.avg_star_texture,
    p.avg_star_value_for_money,

    NOW() AS refreshed_at

FROM product_base p

-- join ke date berdasarkan kapan review terakhir diupdate
LEFT JOIN date_dim dd
    ON dd.full_date = p.review_last_updated_at::DATE
  );
  