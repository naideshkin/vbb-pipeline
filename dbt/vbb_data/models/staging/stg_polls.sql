with source as (

    select * from {{ source('vbb_pipeline', 'raw_departures') }}

),

renamed as (

    select
        source_file,
        stop_id,
        fetched_at,
        toStartOfHour(toTimeZone(fetched_at, 'Europe/Berlin')) as polled_hour

    from source

)

select * from renamed