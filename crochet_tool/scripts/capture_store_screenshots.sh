#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
PORT="${PORT:-8765}"
BASE_URL="http://127.0.0.1:${PORT}"

cd "$ROOT_DIR"

flutter build web \
  -t lib/app_store_screenshot_main.dart \
  --release \
  --no-tree-shake-icons

python3 -m http.server "$PORT" --directory build/web >/tmp/my-stitch-screenshot-server.log 2>&1 &
server_pid="$!"
trap 'kill "$server_pid" >/dev/null 2>&1 || true' EXIT

for _ in {1..50}; do
  if curl -fsS "$BASE_URL" >/dev/null; then
    break
  fi
  sleep 0.2
done

scenes=(
  "01:projects-home"
  "02:project-detail"
  "03:pattern-detail-making"
  "04:stash-list"
  "05:beta-welcome"
  "06:beta-feedback"
)

ios_dir="marketing/app_store/ios/iphone_6_9"
google_dir="marketing/app_store/google_play/phone"
active_ios_dir="marketing/app_store/screenshots/ios_6_9"
active_google_dir="marketing/app_store/screenshots/google_play"
mkdir -p "$ios_dir" "$google_dir"
rm -f "$ios_dir"/*.png "$google_dir"/*.jpg

for scene in "${scenes[@]}"; do
  number="${scene%%:*}"
  slug="${scene#*:}"
  npx -y playwright screenshot \
    --browser chromium \
    --viewport-size "1290,2796" \
    --wait-for-timeout 1800 \
    "$BASE_URL/?target=ios&scene=$slug" \
    "$ios_dir/ios_iphone_6_9_${number}_${slug}.png"
done

for scene in "${scenes[@]}"; do
  number="${scene%%:*}"
  slug="${scene#*:}"
  npx -y playwright screenshot \
    --browser chromium \
    --viewport-size "1080,1920" \
    --wait-for-timeout 1800 \
    "$BASE_URL/?target=google_play&scene=$slug" \
    "$google_dir/google_play_phone_${number}_${slug}.jpg"
done

rm -f "$active_ios_dir"/*.png "$active_google_dir"/*.png "$active_google_dir"/*.jpg
mkdir -p "$active_ios_dir" "$active_google_dir"

for scene in "${scenes[@]}"; do
  number="${scene%%:*}"
  slug="${scene#*:}"
  cp "$ios_dir/ios_iphone_6_9_${number}_${slug}.png" \
    "$active_ios_dir/${number}-${slug}.png"
  cp "$google_dir/google_play_phone_${number}_${slug}.jpg" \
    "$active_google_dir/${number}-${slug}.jpg"
done
