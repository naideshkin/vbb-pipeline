with departures as (

    select * from {{ ref('stg_departures') }}

),

first_last as (

    select
        trip_id,
        stop_id,
        min(fetched_at) as first_fetched_at,
        argMin(delay_seconds, fetched_at) as first_delay_seconds,
        argMax(delay_seconds, fetched_at) as last_delay_seconds
    from departures
    group by
        trip_id,
        stop_id

),

final as (

    select
        trip_id,
        stop_id,
        first_fetched_at,
        first_delay_seconds,
        last_delay_seconds,
        last_delay_seconds - first_delay_seconds as delay_error_seconds
    from first_last
    where
        first_delay_seconds is not null
        and last_delay_seconds is not null

)

select * from final