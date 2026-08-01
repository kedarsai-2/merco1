#!/usr/bin/env bash
# ─────────────────────────────────────────────────────────────────────────────
# Integration test runner for way2news backend.
# ─────────────────────────────────────────────────────────────────────────────
# Prerequisites:
#   1. Docker Desktop running
#   2. Repository checked out at way2news/
#
# Usage:
#   ./run-integration-tests.sh [--build] [--watch] [--test <pattern>]
#
# Options:
#   --build   Rebuild Docker images before starting services
#   --watch   Run in Jest watch mode (--watchAll)
#   --test    Run only tests matching <pattern> (passed to --testPathPattern)
#   --help    Show this message
#
# Environment (set in docker-compose.integration.yml):
#   POSTGRES_DB=way2news_test   JWT_SECRET=...
#   OTP_TEST_MODE=true           OTP_TEST_CODE=123456
# ─────────────────────────────────────────────────────────────────────────────
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT_DIR="$(cd "$SCRIPT_DIR/../.." && pwd)"
export COMPOSE_PROJECT_NAME="${COMPOSE_PROJECT_NAME:-way2news-it}"
COMPOSE_FILE="-f $ROOT_DIR/docker-compose.prod.yml -f $SCRIPT_DIR/docker-compose.integration.yml"

# ── Parse arguments ───────────────────────────────────────────────────────────
BUILD=false
WATCH=false
TEST_PATTERN=""
HELP=false

while [[ $# -gt 0 ]]; do
  case "$1" in
    --build)  BUILD=true; shift ;;
    --watch)  WATCH=true; shift ;;
    --test)   TEST_PATTERN="$2"; shift 2 ;;
    --help|-h) HELP=true; shift ;;
    *)        echo "Unknown option: $1" >&2; HELP=true; shift ;;
  esac
done

if $HELP; then
  sed -n '3,$p' "$0"
  exit 0
fi

# ── Docker compose helpers ───────────────────────────────────────────────────
compose() {
  docker compose $COMPOSE_FILE "$@"
}

check_port_healthy() {
  local port="$1"
  local path="$2"
  curl -sf "http://localhost:${port}${path}" >/dev/null 2>&1
}

services_already_healthy() {
  check_port_healthy 3000 /v1/health \
    && check_port_healthy 3001 /health \
    && check_port_healthy 3002 /v1/health \
    && check_port_healthy 3003 /v1/health
}

STARTED_COMPOSE=false

services_up() {
  compose ps --format json 2>/dev/null \
    | docker compose $COMPOSE_FILE convert --format json 2>/dev/null \
    | jq -r 'any(.State == "running" or .Status == "Up"; .Name)' \
    | grep -q "true"
}

# ── Header ───────────────────────────────────────────────────────────────────
echo ""
echo "══════════════════════════════════════════════════════════════"
echo "  Way2News — Integration Test Runner"
echo "══════════════════════════════════════════════════════════════"
echo ""

# ── Step 1: Build (optional) ─────────────────────────────────────────────────
if $BUILD; then
  echo "▶  Building Docker images..."
  compose build --pull --no-cache user-service content-service feed-service auth-service
else
  echo "▶  Building Docker images (incremental)..."
  compose build --pull user-service content-service feed-service auth-service
fi

# ── Step 2: Start services ───────────────────────────────────────────────────
if services_already_healthy; then
  echo "▶  Services already healthy on ports 3000–3003 — skipping Docker startup"
else
  echo "▶  Starting services (postgres + auth + user + content + feed)..."
  compose up --detach postgres auth-service user-service content-service feed-service
  STARTED_COMPOSE=true

  # ── Step 3: Wait for postgres ─────────────────────────────────────────────────
  echo "▶  Waiting for postgres to be ready..."
  for i in $(seq 1 30); do
    if docker exec "$(compose ps -q postgres)" pg_isready -U postgres -d way2news_test &>/dev/null; then
      echo "    postgres ready ($i/30)"
      break
    fi
    sleep 2
  done

  # ── Step 4: Wait for services to be healthy ──────────────────────────────────
  echo "▶  Waiting for services to become healthy..."
  for service in auth-service user-service content-service feed-service; do
    echo -n "    $service... "
    for i in $(seq 1 30); do
      if docker inspect "$(compose ps -q $service)" \
           --format '{{.State.Health.Status}}' 2>/dev/null | grep -q "healthy"; then
        echo "✓"
        break
      fi
      if [[ $i -eq 30 ]]; then
        echo "TIMEOUT — dumping logs:"
        compose logs --tail=30 "$service"
        echo "FAILED: $service did not become healthy"
        exit 1
      fi
      sleep 2
    done
  done
fi

echo ""
echo "══════════════════════════════════════════════════════════════"
echo "  All services healthy — running tests"
echo "══════════════════════════════════════════════════════════════"
echo ""

# ── Step 5: Run tests ─────────────────────────────────────────────────────────
cd "$SCRIPT_DIR"

JEST_OPTS="--config jest.integration.config.js --testTimeout=30000"

if $WATCH; then
  JEST_OPTS="$JEST_OPTS --watchAll"
fi

if [[ -n "$TEST_PATTERN" ]]; then
  JEST_OPTS="$JEST_OPTS --testPathPattern=$TEST_PATTERN"
fi

# Run tests, capture exit code
npx jest $JEST_OPTS; TEST_EXIT=$?

# ── Step 6: Show relevant logs on failure ─────────────────────────────────────
if [[ $TEST_EXIT -ne 0 ]]; then
  echo ""
  echo "══════════════════════════════════════════════════════════════"
  echo "  Tests FAILED — relevant logs"
  echo "══════════════════════════════════════════════════════════════"
  for service in user-service content-service feed-service auth-service; do
    echo ""
    echo "──── $service (last 20 lines) ────"
    compose logs --tail=20 "$service" 2>&1 | \
      grep -v "password\|secret\|JWT\|token" | tail -20 || true
  done
fi

# ── Cleanup ───────────────────────────────────────────────────────────────────
echo ""
if [[ "${TEARDOWN:-Y}" =~ ^[Yy]$ ]] && $STARTED_COMPOSE; then
  echo "▶  Tearing down..."
  compose down --remove-orphans
  echo "Done."
elif [[ "${TEARDOWN:-Y}" =~ ^[Yy]$ ]]; then
  echo "▶  Skipping teardown (reused existing services on ports 3000–3003)."
else
  echo "▶  Leaving services running (TEARDOWN=n)."
fi

exit $TEST_EXIT
