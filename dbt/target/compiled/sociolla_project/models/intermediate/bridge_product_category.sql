SELECT
    product_id,
    category_id
FROM "sociolla_dw"."staging"."stg_products_categories"
WHERE category_id IS NOT NULL