-- Alerte si un taux d'engagement est négatif ou supérieur à 100 %.
-- Cas réel rencontré : YouTube publie parfois les vues en retard sur une vidéo virale
-- (plus de likes que de vues). On garde la ligne, signalée par has_lagging_view_count,
-- et on l'exclut du calcul de l'engagement médian. D'où un simple avertissement.
{{ config(severity='warn') }}

select video_id, snapshot_date, engagement_rate
from {{ ref('fct_video_daily') }}
where engagement_rate < 0 or engagement_rate > 1
