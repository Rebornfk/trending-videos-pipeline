-- Une ligne par vidéo, par jour et par pays, avec les indicateurs calculés.

with snapshots as (

    select * from {{ ref('stg_youtube__trending') }}

)

select
    snapshot_date,
    region,
    video_id,
    channel_id,
    category_id,
    view_count,
    like_count,
    comment_count,

    -- taux d'engagement : part des spectateurs qui ont liké ou commenté
    round(
        (coalesce(like_count, 0) + coalesce(comment_count, 0))::numeric
        / nullif(view_count, 0),
        4
    ) as engagement_rate,

    -- YouTube met parfois à jour les vues avec du retard sur les vidéos très récentes :
    -- on peut alors avoir plus de likes que de vues. On signale ces lignes.
    coalesce(like_count, 0) > view_count as has_lagging_view_count,

    -- vues gagnées depuis la collecte précédente (null le premier jour)
    view_count - lag(view_count) over (
        partition by region, video_id order by snapshot_date
    ) as views_gained,

    -- temps entre la publication et l'entrée dans les tendances
    round(
        extract(epoch from (snapshot_date::timestamptz - published_at)) / 3600.0,
        1
    ) as hours_since_published

from snapshots
