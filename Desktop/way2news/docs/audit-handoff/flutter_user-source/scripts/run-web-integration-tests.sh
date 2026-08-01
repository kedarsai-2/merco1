#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
# apps/flutter_user -> monorepo root
REPO_ROOT="$(cd "$ROOT/../.." && pwd)"
WEB_PORT="${WEB_PORT:-5175}"
API_BASE_URL="${API_BASE_URL:-http://localhost:8080/v1}"

echo "==> Seeding published articles (if docker is up)"
if docker compose -f "$REPO_ROOT/docker-compose.prod.yml" ps postgres 2>/dev/null | grep -q healthy; then
  bash "$REPO_ROOT/scripts/seed-flutter-user-e2e.sh" || true
fi

echo "==> Building Flutter web (API: $API_BASE_URL)"
cd "$ROOT"
flutter build web --dart-define=API_BASE_URL="$API_BASE_URL" --dart-define=INTEGRATION_TEST_MODE=true

echo "==> Serving web build on http://localhost:$WEB_PORT"
(lsof -ti tcp:"$WEB_PORT" | xargs kill -9 2>/dev/null || true)
python3 -m http.server "$WEB_PORT" --directory build/web >/tmp/flutter-user-web.log 2>&1 &
WEB_PID=$!
cleanup() { kill "$WEB_PID" 2>/dev/null || true; }
trap cleanup EXIT

sleep 2

echo "==> Installing Playwright (if needed) and running web E2E"
cd "$ROOT/e2e"
npm install --no-audit --no-fund
npx playwright install chromium
WEB_BASE_URL="http://localhost:$WEB_PORT" API_BASE_URL="$API_BASE_URL" npx playwright test "$@"
