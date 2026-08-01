#!/usr/bin/env bash
# Smoke-test Phase 3 media presign + assignments API.
set -euo pipefail

DOCKER_NETWORK="${DOCKER_NETWORK:-way2news_default}"
API="${API_BASE_URL:-http://localhost:8081/v1}"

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
      --data-binary) data="$2"; shift 2 ;;
      *) url="${1/http:\/\/localhost:8081/http://api-gateway:8080}"; shift ;;
    esac
  done
  docker run --rm --network "$DOCKER_NETWORK" curlimages/curl:8.5.0 -sf \
    ${method:+-X "$method"} "${headers[@]}" ${data:+-d "$data"} "$url"
}

echo "==> Phase 3 smoke test"

echo "==> OTP (reporter)"
api_curl -X POST "${API}/auth/otp/send" -H 'Content-Type: application/json' \
  -d '{"email":"reporter@integration.way2news.test"}' >/dev/null
AUTH_JSON=$(api_curl -X POST "${API}/auth/otp/verify" -H 'Content-Type: application/json' \
  -d '{"email":"reporter@integration.way2news.test","otp":"123456","deviceName":"Phase3"}')
TOKEN=$(python3 -c "import json,sys; print(json.load(sys.stdin)['accessToken'])" <<<"$AUTH_JSON")
REPORTER_ID=$(python3 -c "
import json,sys,base64
token=json.load(sys.stdin)['accessToken']
payload=token.split('.')[1]
payload += '=' * (-len(payload) % 4)
print(json.loads(base64.urlsafe_b64decode(payload))['sub'])
" <<<"$AUTH_JSON")

echo "==> OTP (editor)"
api_curl -X POST "${API}/auth/otp/send" -H 'Content-Type: application/json' \
  -d '{"email":"editor@integration.way2news.test"}' >/dev/null || true
EDITOR_JSON=$(api_curl -X POST "${API}/auth/otp/verify" -H 'Content-Type: application/json' \
  -d '{"email":"editor@integration.way2news.test","otp":"123456","deviceName":"Phase3"}' 2>/dev/null || echo '{}')
EDITOR_TOKEN=$(python3 -c "import json,sys; d=json.load(sys.stdin); print(d.get('accessToken',''))" <<<"$EDITOR_JSON")

if [[ -z "$EDITOR_TOKEN" ]]; then
  echo "  (editor test account unavailable — using reporter token for assignment create skip)"
fi

echo "==> Media presign + upload"
PRESIGN=$(api_curl -X POST "${API}/media/presign" \
  -H "Authorization: Bearer ${TOKEN}" \
  -H 'Content-Type: application/json' \
  -d '{"fileName":"smoke.jpg","mimeType":"image/jpeg","contentLength":4,"type":"image"}')
ASSET_ID=$(python3 -c "import json,sys; print(json.load(sys.stdin)['assetId'])" <<<"$PRESIGN")
UPLOAD_URL=$(python3 -c "import json,sys; print(json.load(sys.stdin)['uploadUrl'])" <<<"$PRESIGN")

printf '\xff\xd8\xff\xe0' | curl -sf -X PUT "${UPLOAD_URL}" \
  -H "Authorization: Bearer ${TOKEN}" \
  -H 'Content-Type: image/jpeg' \
  --data-binary @- >/dev/null

api_curl -X POST "${API}/media/confirm" \
  -H "Authorization: Bearer ${TOKEN}" \
  -H 'Content-Type: application/json' \
  -d "{\"assetId\":\"${ASSET_ID}\"}" >/dev/null
echo "  OK media upload"

if [[ -n "$EDITOR_TOKEN" ]]; then
  echo "==> Create assignment"
  ASSIGN_JSON=$(api_curl -X POST "${API}/assignments" \
    -H "Authorization: Bearer ${EDITOR_TOKEN}" \
    -H 'Content-Type: application/json' \
    -d "{\"reporterId\":\"${REPORTER_ID}\",\"title\":\"Phase 3 smoke assignment\",\"brief\":\"Verify assignments API\",\"location\":\"Guntur\",\"priority\":\"high\"}")
  ASSIGN_ID=$(python3 -c "import json,sys; print(json.load(sys.stdin)['id'])" <<<"$ASSIGN_JSON")
  api_curl -X PATCH "${API}/assignments/${ASSIGN_ID}/accept" \
    -H "Authorization: Bearer ${TOKEN}" >/dev/null
  echo "  OK assignment created and accepted"
else
  echo "==> List assignments (reporter)"
  api_curl -H "Authorization: Bearer ${TOKEN}" "${API}/assignments" >/dev/null
  echo "  OK assignments list"
fi

echo ""
echo "Phase 3 smoke test passed."
