
    
    select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      
    
  
    
    



select updated_at
from "sociolla_dw"."intermediate"."int_brand_base"
where updated_at is null



  
  
      
    ) dbt_internal_test