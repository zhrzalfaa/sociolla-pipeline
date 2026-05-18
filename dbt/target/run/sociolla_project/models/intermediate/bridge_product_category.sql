
  create view "sociolla_dw"."intermediate"."bridge_product_category__dbt_tmp"
    
    
  as (
    SELECT
    product_id,
    category_id
FROM "sociolla_dw"."staging"."stg_products_categories"
WHERE category_id IS NOT NULL
  );