SELECT
    category_id,
    category_name,
    category_slug
FROM {{ ref('int_product_category') }}