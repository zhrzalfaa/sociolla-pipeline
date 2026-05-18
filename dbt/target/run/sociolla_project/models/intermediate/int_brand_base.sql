
  create view "sociolla_dw"."intermediate"."int_brand_base__dbt_tmp"
    
    
  as (
    SELECT DISTINCT ON (brand_id)
    brand_id,
    brand_name,
    brand_slug,
    brand_country,
    brand_region,
    brand_is_active_sociolla,
    brand_is_active_review,
    NOW() AS updated_at

FROM "sociolla_dw"."staging"."stg_products"
WHERE brand_id IS NOT NULL
ORDER BY brand_id, total_reviews DESC NULLS LAST
  );