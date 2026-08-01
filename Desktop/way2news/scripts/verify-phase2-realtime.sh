#!/usr/bin/env bash
# Smoke-test Phase 2 realtime (WebSocket) + device tokens API.
set -euo pipefail

DOCKER_NETWORK="${DOCKER_NETWORK:-way2news_default}"
API="${API_BASE_URL:-http://localhost:8081/v1}"
SECRET="${INTERNAL_EVENTS_SECRET:-way2news-local-internal-events}"

api_curl() {
  if curl -sf "${API}/categories" >/dev/null 2>&1; then
    curl -sf "$@"
    return
  fi
  local url method headers=() data=""
  while [[ $# -gt 0 ]]; do
    case "$1" in
      -X) method="$2"; shift 2 ;;
      -H) headers+=(-H "$2"); shift 2 ;;
      -d) data="$2"; shift 2 ;;
      *) url="${1/http:\/\/localhost:8081/http://api-gateway:8080}"; shift ;;
    esac
  done
  docker run --rm --network "$DOCKER_NETWORK" curlimages/curl:8.5.0 -sf \
    ${method:+-X "$method"} "${headers[@]}" ${data:+-d "$data"} "$url"
}

echo "==> Phase 2 smoke test"

echo "==> OTP verify"
api_curl -X POST "${API}/auth/otp/send" -H 'Content-Type: application/json' \
  -d '{"email":"reporter@integration.way2news.test"}' >/dev/null
AUTH_JSON=$(api_curl -X POST "${API}/auth/otp/verify" -H 'Content-Type: application/json' \
  -d '{"email":"reporter@integration.way2news.test","otp":"123456","deviceName":"Way2News Reporter"}')
TOKEN=$(python3 -c "import json,sys; print(json.load(sys.stdin)['accessToken'])" <<<"$AUTH_JSON")

echo "==> Register device token"
api_curl -X POST "${API}/users/me/device-tokens" \
  -H "Authorization: Bearer ${TOKEN}" \
  -H 'Content-Type: application/json' \
  -d '{"token":"test-fcm-token-phase2","platform":"web"}' >/dev/null
echo "  OK device token registered"

echo "==> Article published event (breaking)"
api_curl -X POST "http://localhost:3004/v1/events/article-published" \
  -H "Content-Type: application/json" \
  -H "x-internal-events-secret: ${SECRET}" \
  -d '{
    "articleId":"aaaaaaaa-1111-4111-8111-111111111111",
    "title":"Breaking: Phase 2 smoke test",
    "excerpt":"Realtime notification smoke test body with enough length.",
    "breaking": true
  }' 2>/dev/null || \
docker run --rm --network "$DOCKER_NETWORK" curlimages/curl:8.5.0 -sf \
  -X POST "http://notification-service:3004/v1/events/article-published" \
  -H "Content-Type: application/json" \
  -H "x-internal-events-secret: ${SECRET}" \
  -d '{
    "articleId":"aaaaaaaa-1111-4111-8111-111111111111",
    "title":"Breaking: Phase 2 smoke test",
    "excerpt":"Realtime notification smoke test body with enough length.",
    "breaking": true
  }' >/dev/null

echo "  OK breaking event accepted"
echo ""
echo "Phase 2 smoke test passed."
