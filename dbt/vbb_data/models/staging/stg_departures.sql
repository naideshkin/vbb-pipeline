with source as (

    select * from {{ source('vbb_pipeline', 'raw_departures') }}

),

unnested as (

    select
        fetched_at,
        stop_id as queried_stop_id,
        dep

    from source
    array join JSONExtractArrayRaw(response, 'departures') as dep

),

renamed as (

    select
        -- keys
        JSONExtractString(dep, 'tripId') as trip_id,
        JSONExtractString(dep, 'stop', 'id') as stop_id,
        queried_stop_id,

        -- attributes
        JSONExtractString(dep, 'line', 'name') as line_name,
        JSONExtractString(dep, 'line', 'product') as line_product,
        JSONExtractString(dep, 'direction') as direction,
        nullIf(JSONExtractString(dep, 'plannedPlatform'), '') as planned_platform,
        nullIf(JSONExtractString(dep, 'platform'), '') as platform,
        JSONExtractBool(dep, 'cancelled') as is_cancelled,

        -- timestamps and metrics
        fetched_at,
        parseDateTimeBestEffortOrNull(JSONExtract(dep, 'plannedWhen', 'Nullable(String)'), 'UTC') as planned_when,
        parseDateTimeBestEffortOrNull(JSONExtract(dep, 'when', 'Nullable(String)'), 'UTC') as observed_when,
        JSONExtract(dep, 'delay', 'Nullable(Int32)') as delay_seconds

    from unnested

)

select * from renamed