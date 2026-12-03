with departures as (

    select * from {{  ref('int_departures_last')  }}

),

final as (
    
    select 
        line_product,
        count(trip_id) as all_trips,
        countIf(last_is_cancelled = 1) as cancelled_trips,
        cancelled_trips / all_trips as cancelled_ratio
    from departures
    group by line_product

)

select * from final