
    
    select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      
    
  





with validation_errors as (

    select
        product_id, category_id
    from "sociolla_dw"."staging"."stg_products_categories"
    group by product_id, category_id
    having count(*) > 1

)

select *
from validation_errors



  
  
      
    ) dbt_internal_test