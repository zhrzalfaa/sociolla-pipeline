
    
    select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      
    
  
    
    



select combination_id
from "sociolla_dw"."staging"."stg_products_combinations"
where combination_id is null



  
  
      
    ) dbt_internal_test