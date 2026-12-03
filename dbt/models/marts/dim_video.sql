-- Une ligne par vidéo et par pays : ses infos les plus récentes et son parcours dans les tendances.

with snapshots as (

    select * from {{ ref('stg_youtube__trending') }}

),

latest as (

    select distinct on (region, video_id)
        region,
        video_id,
        title,
        channel_id,
        channel_title,
        category_id,
        published_at,
        duration_seconds
    from snapshots
    order by region, video_id, snapshot_date desc

),

history as (

    select
        region,
        video_id,
        min(snapshot_date)  as first_trending_date,
        max(snapshot_date)  as last_trending_date,
        count(*)            as days_in_trending,
        max(view_count)     as peak_view_count
    from snapshots
    group by region, video_id

)

select
    latest.*,
    history.first_trending_date,
    history.last_trending_date,
    history.days_in_trending,
    history.peak_view_count
from latest
join history using (region, video_id)
