
  create view "sociolla_dw"."staging"."stg_products_combinations__dbt_tmp"
    
    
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

deduped_products AS (

    SELECT *
    FROM source_data
    WHERE rn = 1

),

flattened AS (

    SELECT

        (combo->>'_id')::VARCHAR AS combination_id,

        _id::VARCHAR AS product_id,

        combo->'attributes'->'variant'->>'name' AS variant_name,

        combo->>'ean_no' AS ean_no,

        combo->>'reference' AS reference,

        COALESCE(
            (combo->>'price')::NUMERIC,
            0
        ) AS price,

        COALESCE(
            (combo->>'price_after_discount')::NUMERIC,
            0
        ) AS price_after_discount,

        COALESCE(
            (combo->>'stock')::INTEGER,
            0
        ) AS stock,

        COALESCE(
            (combo->>'stock_market_place')::INTEGER,
            0
        ) AS stock_marketplace,

        (combo->>'weight')::NUMERIC
            AS weight,

        COALESCE(
            (combo->>'is_default')::BOOLEAN,
            FALSE
        ) AS is_default,

        COALESCE(
            (combo->>'is_active_in_sociolla')::BOOLEAN,
            FALSE
        ) AS is_active_sociolla,

        COALESCE(
            (combo->>'is_out_of_stock_sociolla')::BOOLEAN,
            FALSE
        ) AS is_out_of_stock,

        COALESCE(
            (combo->>'is_limited')::BOOLEAN,
            FALSE
        ) AS is_limited,

        COALESCE(
            (combo->>'is_exclusive')::BOOLEAN,
            FALSE
        ) AS is_exclusive,

        COALESCE(
            (combo->>'is_pre_order')::BOOLEAN,
            FALSE
        ) AS is_pre_order,

        (combo->>'bpom_expired_at')::DATE
            AS bpom_expired_at,

        COALESCE(
            (combo->>'beauty_points_earned')::INTEGER,
            0
        ) AS beauty_points_earned,

        combo->>'deduction_type'
            AS deduction_type,

        COALESCE(
            (combo->>'deduction_percentage')::NUMERIC,
            0
        ) AS deduction_percentage,

        COALESCE(
            (combo->>'deduction_amount')::NUMERIC,
            0
        ) AS deduction_amount,

        loaded_at AS _loaded_at

    FROM deduped_products,
         LATERAL jsonb_array_elements(
             combinations::JSONB
         ) AS combo

    WHERE combo->>'is_deleted' = 'false'

),

deduplicated AS (

    SELECT *,
           ROW_NUMBER() OVER (
               PARTITION BY combination_id
               ORDER BY _loaded_at DESC
           ) AS rn
    FROM flattened

)

SELECT
    combination_id,
    product_id,
    variant_name,
    ean_no,
    reference,
    price,
    price_after_discount,
    stock,
    stock_marketplace,
    weight,
    is_default,
    is_active_sociolla,
    is_out_of_stock,
    is_limited,
    is_exclusive,
    is_pre_order,
    bpom_expired_at,
    beauty_points_earned,
    deduction_type,
    deduction_percentage,
    deduction_amount,
    _loaded_at

FROM deduplicated
WHERE rn = 1
  );