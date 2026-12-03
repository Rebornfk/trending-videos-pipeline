-- KPIs par niche (catégorie YouTube), par jour et par pays : la table qu'utilise le tableau de bord.

with daily as (

    select * from {{ ref('fct_video_daily') }}

),

videos as (

    select * from {{ ref('dim_video') }}

),

categories as (

    select * from {{ ref('youtube_categories') }}

)

select
    daily.snapshot_date,
    daily.region,
    daily.category_id,
    coalesce(categories.category_name, 'Inconnue')                       as niche,
    count(*)                                                              as nb_videos,
    round(avg(daily.view_count))                                          as avg_views,
    percentile_cont(0.5) within group (order by daily.engagement_rate)
        filter (where not daily.has_lagging_view_count)                   as median_engagement_rate,
    round(avg(daily.hours_since_published), 1)                            as avg_hours_to_trend,
    round(avg(videos.duration_seconds))                                   as avg_duration_seconds,
    sum(daily.views_gained)                                               as total_views_gained
from daily
left join videos
    on daily.region = videos.region and daily.video_id = videos.video_id
left join categories
    on daily.category_id = categories.category_id
group by 1, 2, 3, 4
