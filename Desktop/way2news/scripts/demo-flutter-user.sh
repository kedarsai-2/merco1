#!/usr/bin/env bash
# Seed mock news and launch Flutter User on macOS for local UX preview.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
API_BASE_URL="${API_BASE_URL:-http://localhost:8081/v1}"
DEVICE="${FLUTTER_DEVICE:-macos}"

echo "==> Checking API at ${API_BASE_URL}"
if ! curl -sf "${API_BASE_URL}/categories" >/dev/null 2>&1; then
  echo "Docker stack not reachable. Starting guest-ready stack..."
  bash "$ROOT/scripts/redeploy-guest-ready.sh"
else
  echo "==> Seeding demo articles"
  bash "$ROOT/scripts/seed-flutter-user-e2e.sh"
fi

count="$(curl -sf "${API_BASE_URL}/articles?status=published&limit=20" | python3 -c "import json,sys; print(len(json.load(sys.stdin).get('articles',[])))")"
echo "==> ${count} published article(s) available for the feed"

echo "==> Launching Flutter User on ${DEVICE}"
cd "$ROOT/apps/flutter_user"
flutter pub get
exec flutter run -d "$DEVICE" --dart-define=API_BASE_URL="$API_BASE_URL"
