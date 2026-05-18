





with validation_errors as (

    select
        product_id, category_id
    from "sociolla_dw"."intermediate"."bridge_product_category"
    group by product_id, category_id
    having count(*) > 1

)

select *
from validation_errors


