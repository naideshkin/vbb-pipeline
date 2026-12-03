with departures as (

    select * from {{  ref('int_departures_last')  }}

),

completed_departures as (

    select 
        line_product,
        trip_id,
        last_delay_seconds
    from departures
    where
        not last_is_cancelled
        and last_delay_seconds is not null
        and is_observation_complete = 1

),

final as (

    select 
        line_product,
        count(trip_id) as all_trips,
        count(case when last_delay_seconds < {{  var('delay_threshold_seconds')  }} then 1 end) as punctual_trips,
        punctual_trips / all_trips as punctuality_ratio
    from completed_departures
    group by line_product

)

select * from final
