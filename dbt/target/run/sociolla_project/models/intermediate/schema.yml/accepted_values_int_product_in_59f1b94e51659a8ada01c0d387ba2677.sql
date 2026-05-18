
    
    select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      
    
  
    
    

with all_values as (

    select
        availability_status as value_field,
        count(*) as n_records

    from "sociolla_dw"."intermediate"."int_product_inventory"
    group by availability_status

)

select *
from all_values
where value_field not in (
    'in_stock','low_stock','out_of_stock','unknown'
)



  
  
      
    ) dbt_internal_test