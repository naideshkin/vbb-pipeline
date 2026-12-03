{{ config(materialized='table') }}

with polls as (

    select * from {{ ref('stg_polls') }}

),

bounds as (

    select
        min(polled_hour) as first_hour,
        max(polled_hour) as last_hour

    from polls

),

hours as (

    select
        addHours(
            first_hour,
            arrayJoin(range(toUInt32(dateDiff('hour', first_hour, last_hour) + 1)))
        ) as hour_start

    from bounds

),

stops as (

    select distinct stop_id from polls

),

grid as (

    select
        hours.hour_start,
        stops.stop_id

    from hours
    cross join stops

),

polls_per_hour as (

    select
        polled_hour,
        stop_id,
        count() as polls_count

    from polls
    group by
        polled_hour,
        stop_id

),

final as (

    select
        grid.hour_start,
        toDate(grid.hour_start) as date_day,
        toHour(grid.hour_start) as hour_of_day,
        grid.stop_id,
        polls_per_hour.polls_count,
        polls_per_hour.polls_count / {{ var('expected_polls_per_hour') }} as coverage_ratio

    from grid
    left join polls_per_hour
        on grid.hour_start = polls_per_hour.polled_hour
        and grid.stop_id = polls_per_hour.stop_id

)

select * from final