
  
    

  create  table "sociolla_dw"."marts"."dim_brand__dbt_tmp"
  
  
    as
  
  (
    SELECT
    brand_id,
    brand_name,
    brand_slug,
    brand_country,
    brand_region,
    brand_is_active_sociolla,
    brand_is_active_review,
    updated_at
FROM "sociolla_dw"."intermediate"."int_brand_base"
  );
  