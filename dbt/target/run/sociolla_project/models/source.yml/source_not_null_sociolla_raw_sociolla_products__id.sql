
    
    select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      
    
  
    
    



select _id
from "sociolla_dw"."raw"."sociolla_products"
where _id is null



  
  
      
    ) dbt_internal_test