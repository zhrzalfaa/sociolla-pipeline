
    
    select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      
    
  
    
    

with child as (
    select brand_id as from_field
    from "sociolla_dw"."intermediate"."int_product_base"
    where brand_id is not null
),

parent as (
    select brand_id as to_field
    from "sociolla_dw"."intermediate"."int_brand_base"
)

select
    from_field

from child
left join parent
    on child.from_field = parent.to_field

where parent.to_field is null



  
  
      
    ) dbt_internal_test