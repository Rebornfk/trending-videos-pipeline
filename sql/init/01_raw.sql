CREATE SCHEMA IF NOT EXISTS raw;

CREATE TABLE IF NOT EXISTS raw.youtube_trending (
    snapshot_date DATE        NOT NULL,
    region        TEXT        NOT NULL,
    video_id      TEXT        NOT NULL,
    payload       JSONB       NOT NULL,
    ingested_at   TIMESTAMPTZ NOT NULL DEFAULT now(),
    PRIMARY KEY (snapshot_date, region, video_id)
);