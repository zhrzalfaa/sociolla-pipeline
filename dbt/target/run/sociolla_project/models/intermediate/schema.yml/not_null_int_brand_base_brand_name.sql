
    
    select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      
    
  
    
    



select brand_name
from "sociolla_dw"."intermediate"."int_brand_base"
where brand_name is null



  
  
      
    ) dbt_internal_test