import json
import os
import sys
from datetime import date
from pathlib import Path

import psycopg
from dotenv import load_dotenv
from psycopg.types.json import Jsonb

load_dotenv()

UPSERT_SQL = """
    INSERT INTO raw.youtube_trending (snapshot_date, region, video_id, payload)
    VALUES (%s, %s, %s, %s)
    ON CONFLICT (snapshot_date, region, video_id)
    DO UPDATE SET payload = EXCLUDED.payload, ingested_at = now();
"""


def get_connection():
    return psycopg.connect(
        host="localhost",
        port=5433,
        dbname=os.getenv("WAREHOUSE_DB", "trends"),
        user=os.environ["WAREHOUSE_USER"],
        password=os.environ["WAREHOUSE_PASSWORD"],
    )


def load_file(path, snapshot_date, region="FR"):
    videos = json.loads(Path(path).read_text(encoding="utf-8"))
    rows = [(snapshot_date, region, v["id"], Jsonb(v)) for v in videos]
    with get_connection() as conn:
        with conn.cursor() as cur:
            cur.executemany(UPSERT_SQL, rows)
    return len(rows)


if __name__ == "__main__":
    snapshot = date.fromisoformat(sys.argv[1]) if len(sys.argv) > 1 else date.today()
    path = Path("data/raw") / f"trending_FR_{snapshot}.json"
    n = load_file(path, snapshot)
    print(f"{n} vidéos chargées pour le {snapshot}")