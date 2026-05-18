SELECT
    product_id,
    category_id
FROM {{ ref('stg_products_categories') }}
WHERE category_id IS NOT NULL