
  
    

  create  table "sociolla_dw"."marts"."dim_product__dbt_tmp"
  
  
    as
  
  (
    SELECT
    p.product_id,
    p.product_name,
    p.is_active,
    p.brand_id,
    p.brand_name,
    p.default_category_id,
    p.default_category_name,
    p.review_last_updated_at,
    p._loaded_at

FROM "sociolla_dw"."intermediate"."int_product_base" p
WHERE p.is_active = TRUE
  );
  