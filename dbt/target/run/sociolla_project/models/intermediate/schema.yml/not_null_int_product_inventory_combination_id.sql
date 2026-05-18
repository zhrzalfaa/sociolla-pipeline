
    
    select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      
    
  
    
    



select combination_id
from "sociolla_dw"."intermediate"."int_product_inventory"
where combination_id is null



  
  
      
    ) dbt_internal_test