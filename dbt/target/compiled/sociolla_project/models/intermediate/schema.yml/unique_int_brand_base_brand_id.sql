
    
    

select
    brand_id as unique_field,
    count(*) as n_records

from "sociolla_dw"."intermediate"."int_brand_base"
where brand_id is not null
group by brand_id
having count(*) > 1


