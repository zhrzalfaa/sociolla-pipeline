
  
    

  create  table "sociolla_dw"."marts"."fact_sku_snapshot__dbt_tmp"
  
  
    as
  
  (
    -- Untuk inventory analysis

WITH product_base AS (
    SELECT
        product_id,
        brand_id,
        default_category_id,
        review_last_updated_at
    FROM "sociolla_dw"."intermediate"."int_product_base"
    WHERE is_active = TRUE
),

inventory AS (
    SELECT *
    FROM "sociolla_dw"."intermediate"."int_product_inventory"
),

date_dim AS (
    SELECT date_id, full_date
    FROM "sociolla_dw"."marts"."dim_date"
)

SELECT
    md5(cast(coalesce(cast(i.combination_id as TEXT), '_dbt_utils_surrogate_key_null_') || '-' || coalesce(cast(dd.date_id as TEXT), '_dbt_utils_surrogate_key_null_') as TEXT)) AS fact_id,

    i.combination_id,
    i.product_id,
    p.brand_id,
    p.default_category_id   AS category_id,
    dd.date_id,
    i.price,
    i.stock,
    i.availability_status,
    i.bpom_expired_at,
    i.bpom_status,
    i.days_until_bpom_expiry,
    CASE
        WHEN i.bpom_status = 'expired'        THEN 1
        WHEN i.bpom_status = 'expiring_soon'  THEN 2
        WHEN i.bpom_status = 'valid_short'    THEN 3
        ELSE NULL
    END AS bpom_severity,

    NOW() AS refreshed_at

FROM inventory i

JOIN product_base p
    ON p.product_id = i.product_id

LEFT JOIN date_dim dd
    ON dd.full_date = p.review_last_updated_at::DATE
  );
  