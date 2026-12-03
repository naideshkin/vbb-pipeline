with departures as (

    select * from {{  ref('stg_departures')  }}

),

grouped_departures as (
    
    select
        trip_id,
        stop_id,
        argMax(queried_stop_id, fetched_at) as queried_stop_id,
        argMax(line_name, fetched_at) as line_name,
        argMax(line_product, fetched_at) as line_product,
        argMax(direction, fetched_at) as direction,
        argMax(planned_when, fetched_at) as planned_when,
        max(fetched_at) as last_fetched_at,
        maxIf(fetched_at, delay_seconds is not null) as last_delay_fetched_at,
        argMax(delay_seconds, fetched_at) as last_delay_seconds,
        argMax(is_cancelled, fetched_at) as last_is_cancelled
    from departures
    group by
        trip_id,
        stop_id

),

with_expected_departure as (

    select
        *,
        addSeconds(planned_when, last_delay_seconds) as expected_departure
    from grouped_departures

),

with_gap as (

    select
        *,
        dateDiff('minute', expected_departure, last_delay_fetched_at) as gap_minutes
    from with_expected_departure

),

final as (

    select
        trip_id,
        stop_id,
        queried_stop_id,
        line_name,
        line_product,
        direction,
        planned_when,
        last_fetched_at,
        last_delay_fetched_at,
        last_delay_seconds,
        last_is_cancelled,
        expected_departure,
        gap_minutes,
        case
            when expected_departure is null then null
            when gap_minutes + {{ var('observation_gap_threshold_minutes') }} >= 0 then 1
            else 0
        end as is_observation_complete
    from with_gap

)

select * from final