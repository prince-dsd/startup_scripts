#!/bin/bash

# ------------------- CONFIGURATION -------------------
QUERY="landscape"
CATEGORIES="110"     # General=1, Anime=1, People=0
PURITY="100"         # SFW=0, Sketchy=1, NSFW=0
SORTING="views"  # relevance, date_added, views, favorites, toplist, random
ORDER="desc"         # asc or desc
API_KEY=""           # Optional: "your_api_key_here"
REFRESH_INTERVAL=300  # in seconds
WALLPAPER_DIR="$HOME/wallpapers"
CACHE_FILE="$HOME/wallpaper_cache.txt"
# -----------------------------------------------------

mkdir -p "$WALLPAPER_DIR"
touch "$CACHE_FILE"

# ------------------- SET WALLPAPER FUNCTION -------------------
set_wallpaper() {
    FILE="$1"
    echo "[$(date)] Setting wallpaper: $FILE"
      plasma-apply-wallpaperimage "$FILE"

}
# -----------------------------------------------------

while true; do
    echo "[$(date)] Fetching wallpapers..."
# Assign a random value between 1 and 100 to PAGE
    PAGE=$(( (RANDOM % 100) + 10 ))
    # Build API URL
    URL="https://wallhaven.cc/api/v1/search?q=${QUERY}&categories=${CATEGORIES}&purity=${PURITY}&sorting=${SORTING}&order=${ORDER}&page=${PAGE}"
    if [[ -n "$API_KEY" ]]; then
        URL="${URL}&apikey=${API_KEY}"
    fi

    # Fetch JSON response
    RESPONSE=$(curl -s "$URL")
    if [[ -z "$RESPONSE" ]]; then
        echo "[$(date)] Failed to fetch data."
        sleep "$REFRESH_INTERVAL"
        continue
    fi

    # Parse wallpaper URLs
    echo "$RESPONSE" | jq -r '.data[] | "\(.id) \(.path)"' | while read -r ID URL; do
        if grep -q "$ID" "$CACHE_FILE"; then
            echo "[$(date)] Already downloaded: $ID"
        else
            FILENAME=$(basename "$URL")
            DEST="$WALLPAPER_DIR/$FILENAME"
            echo "[$(date)] Downloading: $FILENAME"

            curl -L -o "$DEST" "$URL"
            if [[ $? -eq 0 ]]; then
                echo "$ID" >> "$CACHE_FILE"
                set_wallpaper "$DEST"
                break  # Only set the first new wallpaper per refresh
            else
                echo "[$(date)] Failed to download: $FILENAME"
            fi
        fi
    done

    echo "[$(date)] Sleeping for $REFRESH_INTERVAL seconds..."
    sleep "$REFRESH_INTERVAL"
done
