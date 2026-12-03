with source as (

    select * from {{ source('raw', 'youtube_trending') }}

),

renamed as (

    select
        snapshot_date,
        region,
        video_id,
        payload -> 'snippet' ->> 'title'                        as title,
        payload -> 'snippet' ->> 'channelId'                    as channel_id,
        payload -> 'snippet' ->> 'channelTitle'                 as channel_title,
        (payload -> 'snippet' ->> 'categoryId')::int            as category_id,
        (payload -> 'snippet' ->> 'publishedAt')::timestamptz   as published_at,
        (payload -> 'statistics' ->> 'viewCount')::bigint       as view_count,
        (payload -> 'statistics' ->> 'likeCount')::bigint       as like_count,
        (payload -> 'statistics' ->> 'commentCount')::bigint    as comment_count,
        payload -> 'contentDetails' ->> 'duration'              as duration_iso,
        ingested_at
    from source

)

select
    *,
    coalesce(substring(duration_iso from '(\d+)H')::int, 0) * 3600
      + coalesce(substring(duration_iso from '(\d+)M')::int, 0) * 60
      + coalesce(substring(duration_iso from '(\d+)S')::int, 0) as duration_seconds
from renamed
