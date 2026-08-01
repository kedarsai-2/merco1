#!/usr/bin/env bash
# Run Flutter User integration tests against the Docker microservice stack.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
APP_DIR="$ROOT/apps/flutter_user"
COMPOSE=(docker compose -f "$ROOT/docker-compose.prod.yml")
API_BASE_URL="${API_BASE_URL:-http://localhost:8081/v1}"
DEVICE="${FLUTTER_DEVICE:-macos}"
MAX_WAIT="${DOCKER_HEALTH_WAIT_SEC:-180}"

echo "==> Ensuring Docker stack is up"
if ! "${COMPOSE[@]}" ps --status running 2>/dev/null | grep -q api-gateway; then
  "${COMPOSE[@]}" up -d
fi
"${COMPOSE[@]}" restart api-gateway >/dev/null 2>&1 || true

echo "==> Waiting for API gateway (max ${MAX_WAIT}s)"
deadline=$((SECONDS + MAX_WAIT))
until curl -sf "${API_BASE_URL}/health" >/dev/null 2>&1; do
  if (( SECONDS >= deadline )); then
    echo "ERROR: API gateway did not become healthy at ${API_BASE_URL}" >&2
    "${COMPOSE[@]}" ps >&2 || true
    exit 1
  fi
  sleep 3
done
echo "    Gateway healthy."

echo "==> Seeding published articles for deterministic assertions"
bash "$ROOT/scripts/seed-flutter-user-e2e.sh"

echo "==> Running Flutter integration tests (device: ${DEVICE})"
cd "$APP_DIR"
flutter test integration_test/app_test.dart \
  -d "$DEVICE" \
  --dart-define=API_BASE_URL="$API_BASE_URL" \
  --dart-define=OTP_TEST_CODE="${OTP_TEST_CODE:-123456}" \
  --dart-define=INTEGRATION_TEST_MODE=true \
  "$@"
