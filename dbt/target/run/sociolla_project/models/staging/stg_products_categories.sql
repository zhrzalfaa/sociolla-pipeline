
  create view "sociolla_dw"."staging"."stg_products_categories__dbt_tmp"
    
    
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

        _id::VARCHAR AS product_id,

        cat->>'id' AS category_id,

        cat->>'name' AS category_name,

        cat->>'slug' AS category_slug,

        loaded_at AS _loaded_at

    FROM deduped_products,
         LATERAL jsonb_array_elements(
             categories::JSONB
         ) AS cat

),

deduplicated AS (

    SELECT *,
           ROW_NUMBER() OVER (
               PARTITION BY product_id, category_id
               ORDER BY _loaded_at DESC
           ) AS rn
    FROM flattened

)

SELECT
    product_id,
    category_id,
    category_name,
    category_slug

FROM deduplicated
WHERE rn = 1
  );