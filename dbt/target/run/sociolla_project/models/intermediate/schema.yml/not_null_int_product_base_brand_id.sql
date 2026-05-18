
    
    select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      
    
  
    
    



select brand_id
from "sociolla_dw"."intermediate"."int_product_base"
where brand_id is null



  
  
      
    ) dbt_internal_test