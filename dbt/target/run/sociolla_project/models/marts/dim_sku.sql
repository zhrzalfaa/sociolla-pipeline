
  
    

  create  table "sociolla_dw"."marts"."dim_sku__dbt_tmp"
  
  
    as
  
  (
    SELECT
    i.combination_id,
    i.product_id,
    i.variant_name,
    i.ean_no,
    i.reference,
    i.price,
    i.stock,
    i.availability_status,
    i.weight,
    i.is_default,
    i.is_out_of_stock,
    i.is_limited,
    i.is_exclusive,
    i.is_pre_order,
    i.beauty_points_earned,
    i.bpom_expired_at,
    i.bpom_status,
    i.days_until_bpom_expiry

FROM "sociolla_dw"."intermediate"."int_product_inventory" i
  );
  