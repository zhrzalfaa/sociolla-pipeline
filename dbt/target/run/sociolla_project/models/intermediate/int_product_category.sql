
  create view "sociolla_dw"."intermediate"."int_product_category__dbt_tmp"
    
    
  as (
    SELECT
    pc.product_id,
    pc.category_id,
    pc.category_name,
    pc.category_slug

FROM "sociolla_dw"."staging"."stg_products_categories" pc

WHERE pc.product_id IS NOT NULL
  AND pc.category_id IS NOT NULL
  );