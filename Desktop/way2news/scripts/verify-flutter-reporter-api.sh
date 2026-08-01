#!/usr/bin/env bash
# Smoke-test reporter API flows against the local Docker gateway.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
HOST_API="${API_BASE_URL:-http://localhost:8081/v1}"
DOCKER_NETWORK="${DOCKER_NETWORK:-way2news_default}"
TEST_EMAIL="${REPORTER_TEST_EMAIL:-reporter@integration.way2news.test}"
TEST_OTP="${OTP_TEST_CODE:-123456}"

api_curl() {
  if curl -sf "${HOST_API}/categories" >/dev/null 2>&1; then
    curl -sf "$@"
    return
  fi

  echo "  (host gateway on :8081 unavailable — using Docker network)" >&2
  local url method headers=() data=""
  while [[ $# -gt 0 ]]; do
    case "$1" in
      -X) method="$2"; shift 2 ;;
      -H) headers+=(-H "$2"); shift 2 ;;
      -d) data="$2"; shift 2 ;;
      *)
        url="${1/http:\/\/localhost:8081/http://api-gateway:8080}"
        shift
        ;;
    esac
  done

  docker run --rm --network "$DOCKER_NETWORK" curlimages/curl:8.5.0 -sf \
    ${method:+-X "$method"} \
    "${headers[@]}" \
    ${data:+-d "$data"} \
    "$url"
}

echo "==> Reporter API smoke test @ ${HOST_API}"

echo "==> OTP send"
api_curl -X POST "${HOST_API}/auth/otp/send" \
  -H 'Content-Type: application/json' \
  -d "{\"email\":\"${TEST_EMAIL}\"}" >/dev/null

echo "==> OTP verify"
AUTH_JSON=$(api_curl -X POST "${HOST_API}/auth/otp/verify" \
  -H 'Content-Type: application/json' \
  -d "{\"email\":\"${TEST_EMAIL}\",\"otp\":\"${TEST_OTP}\",\"deviceName\":\"Way2News Reporter\"}")

ACCESS_TOKEN=$(python3 -c "import json,sys; print(json.load(sys.stdin)['accessToken'])" <<<"$AUTH_JSON")
USER_ID=$(api_curl "${HOST_API}/users/me" \
  -H "Authorization: Bearer ${ACCESS_TOKEN}" \
  | python3 -c "import json,sys; print(json.load(sys.stdin)['id'])")

echo "  OK authenticated reporter user ${USER_ID}"

CONTENT="Reporter smoke test body with enough characters for content-service validation rules and draft storage."

echo "==> Create draft article"
ARTICLE_JSON=$(api_curl -X POST "${HOST_API}/articles" \
  -H "Authorization: Bearer ${ACCESS_TOKEN}" \
  -H 'Content-Type: application/json' \
  -d "{
    \"title\": \"Reporter smoke test $(date +%s)\",
    \"excerpt\": \"Smoke test excerpt\",
    \"content\": \"${CONTENT}\",
    \"authorId\": \"${USER_ID}\",
    \"publisherId\": \"00000000-0000-4000-8000-000000000001\",
    \"regionId\": \"00000000-0000-4000-8000-000000000010\",
    \"categoryId\": \"00000000-0000-4000-8000-000000000001\"
  }")

ARTICLE_ID=$(python3 -c "import json,sys; print(json.load(sys.stdin)['id'])" <<<"$ARTICLE_JSON")
echo "  OK created draft ${ARTICLE_ID}"

echo "==> List reporter drafts"
api_curl "${HOST_API}/articles?authorId=${USER_ID}&status=draft&limit=5" \
  -H "Authorization: Bearer ${ACCESS_TOKEN}" \
  | python3 -c "
import json, sys
body = json.load(sys.stdin)
articles = body.get('articles') or []
if not any(a.get('id') == '${ARTICLE_ID}' for a in articles):
    raise SystemExit('Created draft not returned in author list')
print(f'  OK listed {len(articles)} draft(s)')
"

echo "==> Update draft"
api_curl -X PATCH "${HOST_API}/articles/${ARTICLE_ID}" \
  -H "Authorization: Bearer ${ACCESS_TOKEN}" \
  -H 'Content-Type: application/json' \
  -d "{\"title\":\"Reporter smoke test updated $(date +%s)\"}" >/dev/null
echo "  OK patched draft"

echo ""
echo "Reporter API smoke test passed."
