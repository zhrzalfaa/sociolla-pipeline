
    
    

select
    combination_id as unique_field,
    count(*) as n_records

from "sociolla_dw"."staging"."stg_products_combinations"
where combination_id is not null
group by combination_id
having count(*) > 1


