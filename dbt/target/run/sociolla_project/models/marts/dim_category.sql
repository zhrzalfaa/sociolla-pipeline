
  
    

  create  table "sociolla_dw"."marts"."dim_category__dbt_tmp"
  
  
    as
  
  (
    SELECT
    category_id,
    category_name,
    category_slug
FROM "sociolla_dw"."intermediate"."int_product_category"
  );
  