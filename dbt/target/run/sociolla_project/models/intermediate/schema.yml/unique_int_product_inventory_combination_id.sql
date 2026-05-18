
    
    select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      
    
  
    
    

select
    combination_id as unique_field,
    count(*) as n_records

from "sociolla_dw"."intermediate"."int_product_inventory"
where combination_id is not null
group by combination_id
having count(*) > 1



  
  
      
    ) dbt_internal_test