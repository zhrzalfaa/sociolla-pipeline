
    
    select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      
    
  
    
    



select total_products
from "sociolla_dw"."intermediate"."int_brand_base"
where total_products is null



  
  
      
    ) dbt_internal_test