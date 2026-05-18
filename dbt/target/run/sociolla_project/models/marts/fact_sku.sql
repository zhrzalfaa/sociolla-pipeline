
  
    

  create  table "sociolla_dw"."marts"."fact_sku__dbt_tmp"
  
  
    as
  
  (
    -- fact_sku_snapshot
-- Grain: 1 baris per combination_id × date_id
-- Untuk analisis: inventory, BPOM tracker, harga asli vs diskon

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

    -- keys
    i.combination_id,
    i.product_id,
    p.brand_id,
    p.default_category_id   AS category_id,
    dd.date_id,

    -- harga
    i.price,
    i.price_after_discount,

    -- diskon
    CASE
        WHEN i.price > 0 AND i.price_after_discount < i.price
        THEN i.price - i.price_after_discount
        ELSE 0
    END AS discount_amount,

    CASE
        WHEN i.price > 0 AND i.price_after_discount < i.price
        THEN ROUND((i.price - i.price_after_discount) / i.price * 100, 2)
        ELSE 0
    END AS discount_pct,

    -- flag harga asli vs diskon (untuk visualisasi Power BI)
    CASE
        WHEN i.price > 0 AND i.price_after_discount < i.price
        THEN 'Discounted'
        ELSE 'Original Price'
    END AS price_type,

    -- stock & availability
    i.stock,
    i.stock_marketplace,
    i.availability_status,

    -- bpom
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
  