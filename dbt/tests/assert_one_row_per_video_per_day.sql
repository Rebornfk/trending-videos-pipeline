-- Échoue si une vidéo apparaît plus d'une fois pour un même jour et un même pays.
select snapshot_date, region, video_id, count(*) as nb
from {{ ref('fct_video_daily') }}
group by 1, 2, 3
having count(*) > 1
