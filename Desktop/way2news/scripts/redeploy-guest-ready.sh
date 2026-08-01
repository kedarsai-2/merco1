#!/usr/bin/env bash
# Rebuild content-service with guest-public read APIs and verify the stack.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
COMPOSE=(docker compose -f "$ROOT/docker-compose.prod.yml")
API_BASE_URL="${API_BASE_URL:-http://localhost:8081/v1}"
MAX_WAIT="${DOCKER_HEALTH_WAIT_SEC:-240}"

echo "==> Building and starting content-service + api-gateway"
"${COMPOSE[@]}" up -d --build content-service
# Nginx caches upstream IPs — recreate gateway after content-service rebuild.
"${COMPOSE[@]}" up -d --force-recreate api-gateway

echo "==> Waiting for gateway (max ${MAX_WAIT}s)"
deadline=$((SECONDS + MAX_WAIT))
until curl -sf "${API_BASE_URL}/categories" >/dev/null 2>&1; do
  if (( SECONDS >= deadline )); then
    echo "ERROR: gateway not healthy at ${API_BASE_URL}" >&2
    "${COMPOSE[@]}" ps >&2 || true
    exit 1
  fi
  sleep 3
done

echo "==> Seeding published articles"
bash "$ROOT/scripts/seed-flutter-user-e2e.sh"

echo "==> Verifying guest-public endpoints"
curl -sf "${API_BASE_URL}/articles?status=published&limit=3" | python3 -c "
import json, sys
body = json.load(sys.stdin)
articles = body.get('articles') or []
if not articles:
    raise SystemExit('No published articles returned for guest feed')
print(f'  OK guest feed: {len(articles)} article(s)')
"

curl -sf "${API_BASE_URL}/articles/aaaaaaaa-1111-4111-8111-111111111111" | python3 -c "
import json, sys
body = json.load(sys.stdin)
if body.get('status') != 'published':
    raise SystemExit('Seeded article not published')
print('  OK guest article detail')
"

curl -sf "${API_BASE_URL}/search?q=metro&limit=5" | python3 -c "
import json, sys
json.load(sys.stdin)
print('  OK guest search')
"

echo ""
echo "Guest-ready stack is up at ${API_BASE_URL}"
echo "Run integration tests: npm run test:flutter-user:integration"
