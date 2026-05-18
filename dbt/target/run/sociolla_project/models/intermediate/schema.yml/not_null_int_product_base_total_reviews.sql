
    
    select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      
    
  
    
    



select total_reviews
from "sociolla_dw"."intermediate"."int_product_base"
where total_reviews is null



  
  
      
    ) dbt_internal_test