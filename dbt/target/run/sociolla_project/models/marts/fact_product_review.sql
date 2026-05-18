
  
    

  create  table "sociolla_dw"."marts"."fact_product_review__dbt_tmp"
  
  
    as
  
  (
    WITH product_base AS (
    SELECT *
    FROM "sociolla_dw"."intermediate"."int_product_base"
    WHERE is_active = TRUE
),

inventory AS (
    SELECT *
    FROM "sociolla_dw"."intermediate"."int_product_inventory"
),

date_dim AS (
    SELECT
        date_id,
        full_date
    FROM "sociolla_dw"."marts"."dim_date"
)

SELECT

    md5(cast(coalesce(cast(p.product_id as TEXT), '_dbt_utils_surrogate_key_null_') || '-' || coalesce(cast(i.combination_id as TEXT), '_dbt_utils_surrogate_key_null_') || '-' || coalesce(cast(dd.date_id as TEXT), '_dbt_utils_surrogate_key_null_') as TEXT)) AS fact_id,

    p.product_id,
    p.brand_id,
    i.combination_id,
    dd.date_id,

    -- inventory metrics
    i.price,
    i.price_after_discount,
    i.stock,
    i.stock_marketplace,
    i.availability_status,

    -- discount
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

    -- bpom
    i.bpom_expired_at,
    i.bpom_status,
    i.days_until_bpom_expiry,

    CASE
        WHEN i.bpom_status = 'expired' THEN 1
        WHEN i.bpom_status = 'expiring_soon' THEN 2
        WHEN i.bpom_status = 'valid_short' THEN 3
        ELSE NULL
    END AS bpom_severity,

    NOW() AS refreshed_at

FROM product_base p

JOIN inventory i
    ON i.product_id = p.product_id

LEFT JOIN date_dim dd
    ON dd.full_date = p.review_last_updated_at::DATE
  );
  