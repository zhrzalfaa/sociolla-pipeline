
  create view "sociolla_dw"."staging"."stg_products__dbt_tmp"
    
    
  as (
    WITH source_data AS (

    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY _id
            ORDER BY loaded_at DESC
        ) AS rn

    FROM "sociolla_dw"."raw"."sociolla_products"

),

base AS (

    SELECT
        _id::VARCHAR                                AS product_id,
        name                                        AS product_name,

        -- is_active level produk — sering NULL di raw data
        CASE
            WHEN LOWER(TRIM(is_active::TEXT))
                IN ('true', 't', '1')               THEN TRUE
            WHEN LOWER(TRIM(is_active::TEXT))
                IN ('false', 'f', '0')              THEN FALSE
            ELSE FALSE
        END                                         AS is_active_raw,

        -- ✅ TAMBAHAN: is_active_in_sociolla dari combinations[0]
        -- lebih reliable karena tidak pernah NULL
        CASE
            WHEN LOWER(
                combinations::JSONB -> 0 ->>'is_active_in_sociolla'
            ) IN ('true', 't', '1')                 THEN TRUE
            ELSE FALSE
        END                                         AS is_active_in_sociolla,

        -- ✅ TAMBAHAN: is_in_stock dari level produk
        CASE
            WHEN LOWER(TRIM(is_in_stock::TEXT))
                IN ('true', 't', '1')               THEN TRUE
            ELSE FALSE
        END                                         AS is_in_stock,

        CASE
            WHEN LOWER(TRIM(is_dangerous::TEXT))
                IN ('true', 't', '1')               THEN TRUE
            WHEN LOWER(TRIM(is_dangerous::TEXT))
                IN ('false', 'f', '0')              THEN FALSE
            ELSE FALSE
        END                                         AS is_dangerous,

        description                                 AS description_html,

        brand::JSONB                                AS brand,
        default_category::JSONB                     AS default_category,
        review_stats::JSONB                         AS review_stats,

        loaded_at                                   AS _loaded_at

    FROM source_data
    WHERE rn = 1

)

SELECT
    product_id,
    product_name,

    -- ✅ is_active_flag: kolom utama yang dipakai filter downstream
    -- prioritaskan is_active_in_sociolla karena lebih reliable
    CASE
        WHEN is_active_in_sociolla = TRUE THEN TRUE
        WHEN is_active_raw = TRUE         THEN TRUE
        ELSE FALSE
    END                                             AS is_active,

    -- simpan keduanya untuk audit & debugging
    is_active_raw,
    is_active_in_sociolla,
    is_in_stock,

    is_dangerous,
    description_html,

    -- ── brand ─────────────────────────────────────────────────
    brand->>'id'                                    AS brand_id,
    brand->>'name'                                  AS brand_name,
    brand->>'slug'                                  AS brand_slug,
    brand->>'country'                               AS brand_country,
    brand->>'region'                                AS brand_region,

    CASE
        WHEN LOWER(brand->>'is_active_in_sociolla')
            IN ('true', 't', '1')                   THEN TRUE
        ELSE FALSE
    END                                             AS brand_is_active_sociolla,

    CASE
        WHEN LOWER(brand->>'is_active_in_review')
            IN ('true', 't', '1')                   THEN TRUE
        ELSE FALSE
    END                                             AS brand_is_active_review,

    -- ── default_category ─────────────────────────────────────
    default_category->>'id'                         AS default_category_id,
    default_category->>'name'                       AS default_category_name,
    default_category->>'slug'                       AS default_category_slug,

    -- ── review_stats ─────────────────────────────────────────
    COALESCE(
        (review_stats->>'average_rating')::NUMERIC, 0
    )                                               AS avg_rating,

    COALESCE(
        (review_stats->>'total_reviews')::INTEGER, 0
    )                                               AS total_reviews,

    COALESCE(
        (review_stats->>'total_recommended_count')::INTEGER, 0
    )                                               AS total_recommended,

    COALESCE(
        (review_stats->'average_rating_by_types'->>'star_effectiveness')::NUMERIC, 0
    )                                               AS avg_star_effectiveness,

    COALESCE(
        (review_stats->'average_rating_by_types'->>'star_packaging')::NUMERIC, 0
    )                                               AS avg_star_packaging,

    COALESCE(
        (review_stats->'average_rating_by_types'->>'star_texture')::NUMERIC, 0
    )                                               AS avg_star_texture,

    COALESCE(
        (review_stats->'average_rating_by_types'->>'star_value_for_money')::NUMERIC, 0
    )                                               AS avg_star_value_for_money,

    COALESCE(
        (review_stats->>'total_repurchase_yes_count')::INTEGER, 0
    )                                               AS total_repurchase_yes,

    COALESCE(
        (review_stats->>'total_repurchase_no_count')::INTEGER, 0
    )                                               AS total_repurchase_no,

    COALESCE(
        (review_stats->>'total_repurchase_maybe_count')::INTEGER, 0
    )                                               AS total_repurchase_maybe,

    review_stats->>'last_updated_at'                AS review_last_updated_at,

    _loaded_at

FROM base
  );