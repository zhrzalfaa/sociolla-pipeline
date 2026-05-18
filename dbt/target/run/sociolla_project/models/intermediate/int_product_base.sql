
  create view "sociolla_dw"."intermediate"."int_product_base__dbt_tmp"
    
    
  as (
    SELECT
    product_id,
    product_name,
    is_active,
    brand_id,
    brand_name,
    default_category_id,
    default_category_name,
    avg_rating,
    total_reviews,
    total_recommended,
    total_repurchase_yes,
    total_repurchase_no,
    total_repurchase_maybe,
    avg_star_effectiveness,
    avg_star_packaging,
    avg_star_texture,
    avg_star_value_for_money,
    review_last_updated_at,
    _loaded_at

FROM "sociolla_dw"."staging"."stg_products"
  );