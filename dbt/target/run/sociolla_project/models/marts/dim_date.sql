
  
    

  create  table "sociolla_dw"."marts"."dim_date__dbt_tmp"
  
  
    as
  
  (
    -- Dibuat dari review_last_updated_at di stg_products

WITH dates AS (
    SELECT DISTINCT
        review_last_updated_at::DATE AS full_date
    FROM "sociolla_dw"."staging"."stg_products"
    WHERE review_last_updated_at IS NOT NULL
)
SELECT
    TO_CHAR(full_date, 'YYYYMMDD')::INTEGER AS date_id,

    full_date,

    DATE_PART('year',    full_date)::INTEGER AS year,
    DATE_PART('quarter', full_date)::INTEGER AS quarter,
    DATE_PART('month',   full_date)::INTEGER AS month,
    DATE_PART('week',    full_date)::INTEGER AS week,
    DATE_PART('dow',     full_date)::INTEGER AS day_of_week,

    TO_CHAR(full_date, 'Month') AS month_name,
    TO_CHAR(full_date, 'Day') AS day_name,
    'Q' || DATE_PART('quarter', full_date)::TEXT
    || ' '
    || DATE_PART('year', full_date)::TEXT AS quarter_label

FROM dates
ORDER BY full_date
  );
  