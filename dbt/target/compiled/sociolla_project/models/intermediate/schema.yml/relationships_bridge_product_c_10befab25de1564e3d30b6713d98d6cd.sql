
    
    

with child as (
    select product_id as from_field
    from "sociolla_dw"."intermediate"."bridge_product_category"
    where product_id is not null
),

parent as (
    select product_id as to_field
    from "sociolla_dw"."intermediate"."int_product_base"
)

select
    from_field

from child
left join parent
    on child.from_field = parent.to_field

where parent.to_field is null


