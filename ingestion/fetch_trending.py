import json
import os
from datetime import date
from pathlib import Path

import requests
from dotenv import load_dotenv

load_dotenv()
API_KEY = os.environ["YOUTUBE_API_KEY"]
URL = "https://www.googleapis.com/youtube/v3/videos"


def fetch_trending(region="FR", max_results=50):
    params = {
        "part": "snippet,statistics,contentDetails",
        "chart": "mostPopular",
        "regionCode": region,
        "maxResults": max_results,
        "key": API_KEY,
    }
    response = requests.get(URL, params=params, timeout=30)
    response.raise_for_status()
    return response.json()["items"]


if __name__ == "__main__":
    videos = fetch_trending()
    print(f"{len(videos)} vidéos récupérées")
    for v in videos[:5]:
        print(v["snippet"]["title"], "-", v["statistics"].get("viewCount"), "vues")

    out = Path("data/raw") / f"trending_FR_{date.today()}.json"
    out.parent.mkdir(parents=True, exist_ok=True)
    out.write_text(json.dumps(videos, ensure_ascii=False, indent=2), encoding="utf-8")
    print("Sauvegardé dans", out)