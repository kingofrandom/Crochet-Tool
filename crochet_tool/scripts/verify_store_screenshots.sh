#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT_DIR"

failures=0

check_size() {
  local file="$1"
  local expected_width="$2"
  local expected_height="$3"

  if [[ ! -f "$file" ]]; then
    printf 'FAIL missing %s\n' "$file"
    failures=$((failures + 1))
    return
  fi

  local actual_width actual_height
  actual_width="$(sips -g pixelWidth "$file" 2>/dev/null | awk '/pixelWidth/{print $2}')"
  actual_height="$(sips -g pixelHeight "$file" 2>/dev/null | awk '/pixelHeight/{print $2}')"

  if [[ "$actual_width" == "$expected_width" && "$actual_height" == "$expected_height" ]]; then
    printf 'OK   %s %sx%s\n' "$file" "$actual_width" "$actual_height"
  else
    printf 'FAIL %s expected %sx%s got %sx%s\n' \
      "$file" "$expected_width" "$expected_height" "$actual_width" "$actual_height"
    failures=$((failures + 1))
  fi
}

scenes=(
  "01_projects-home"
  "02_project-detail"
  "03_pattern-detail-making"
  "04_stash-list"
  "05_beta-welcome"
  "06_beta-feedback"
)

for scene in "${scenes[@]}"; do
  check_size "marketing/app_store/ios/iphone_6_9/ios_iphone_6_9_${scene}.png" 1290 2796
done

for scene in "${scenes[@]}"; do
  check_size "marketing/app_store/google_play/phone/google_play_phone_${scene}.jpg" 1080 1920
done

active_scenes=(
  "01-projects-home"
  "02-project-detail"
  "03-pattern-detail-making"
  "04-stash-list"
  "05-beta-welcome"
  "06-beta-feedback"
)

for scene in "${active_scenes[@]}"; do
  check_size "marketing/app_store/screenshots/ios_6_9/${scene}.png" 1290 2796
done

for scene in "${active_scenes[@]}"; do
  check_size "marketing/app_store/screenshots/google_play/${scene}.jpg" 1080 1920
done

if [[ "$failures" -gt 0 ]]; then
  printf '\nScreenshot verification failed with %s issue(s).\n' "$failures"
  exit 1
fi

printf '\nScreenshot verification passed.\n'
