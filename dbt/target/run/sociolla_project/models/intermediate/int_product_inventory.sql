
  create view "sociolla_dw"."intermediate"."int_product_inventory__dbt_tmp"
    
    
  as (
    SELECT
    c.combination_id,
    c.product_id,
    c.variant_name,
    c.ean_no,
    c.reference,
    c.price,
    c.price_after_discount,
    c.stock,
    c.stock_marketplace,
    c.weight,
    c.is_default,
    c.is_out_of_stock,
    c.is_limited,
    c.is_exclusive,
    c.is_pre_order,
    c.bpom_expired_at,
    c.beauty_points_earned,
    c.deduction_type,
    c.deduction_percentage,
    c.deduction_amount,

    -- availability status
    CASE
        WHEN c.is_out_of_stock = TRUE OR c.stock = 0 THEN 'out_of_stock'
        WHEN c.stock BETWEEN 1 AND 10 THEN 'low_stock'
        WHEN c.stock > 10 THEN 'in_stock'
        ELSE 'unknown'
    END AS availability_status,

    -- EXPIRE status
    CASE
        WHEN c.bpom_expired_at IS NULL THEN 'unknown'
        WHEN c.bpom_expired_at < CURRENT_DATE THEN 'expired'
        WHEN c.bpom_expired_at < CURRENT_DATE + 90 THEN 'expiring_soon'
        WHEN c.bpom_expired_at < CURRENT_DATE + 365 THEN 'valid_short'
        ELSE 'valid'
    END AS bpom_status,

    DATE_PART('day', c.bpom_expired_at::TIMESTAMP - NOW()) AS days_until_bpom_expiry

FROM "sociolla_dw"."staging"."stg_products_combinations" c

WHERE c.is_active_sociolla = TRUE
  );