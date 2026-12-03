with departures as (

    select * from {{  ref('int_departures_last')  }}

),

first_last as (

    select * from {{ ref('int_departures_first_last')  }}

),

completed_trips as (

    select 
        f.trip_id, 
        d.line_product,
        f.first_delay_seconds,
        f.last_delay_seconds,
        f.delay_error_seconds
    from first_last as f
    join departures as d
        on f.trip_id = d.trip_id
        and f.stop_id = d.stop_id
    where
        not d.last_is_cancelled
        and d.is_observation_complete = 1

),

final as (

    select 
        line_product,
        count(trip_id) as all_trips,
        countIf(first_delay_seconds = last_delay_seconds) as unchanged_trips, 
        unchanged_trips / all_trips as unchanged_ratio, 
        avg(abs(delay_error_seconds)) as avg_abs_error_seconds, 
        quantile(0.9)(abs(delay_error_seconds)) as p90_abs_error_seconds, 
        avg(delay_error_seconds) as avg_error_seconds
    from completed_trips
    group by line_product

)

select * from final