with mart as (
    select
    sum(all_trips) as mart_total
    from {{ ref('mart_cancellations') }}
),
int as (
    select
    count() as int_total
    from {{ ref('int_departures_last') }}
)

select
    mart_total,
    int_total
from mart
cross join int
where mart_total != int_total