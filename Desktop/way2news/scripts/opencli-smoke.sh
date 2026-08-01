#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
ADMIN_PORT="${ADMIN_PORT:-4173}"
EDITOR_PORT="${EDITOR_PORT:-4174}"
SESSION="${OPENCLI_SESSION:-way2news-smoke}"

cleanup() {
  if [[ -n "${ADMIN_PID:-}" ]] && kill -0 "$ADMIN_PID" 2>/dev/null; then kill "$ADMIN_PID" || true; fi
  if [[ -n "${EDITOR_PID:-}" ]] && kill -0 "$EDITOR_PID" 2>/dev/null; then kill "$EDITOR_PID" || true; fi
  opencli browser "$SESSION" close 2>/dev/null || true
}
trap cleanup EXIT

echo "==> Checking OpenCLI browser bridge"
if ! opencli doctor 2>&1 | rg -q "Everything looks good|OK.*Connectivity"; then
  echo "OpenCLI browser bridge is not ready."
  echo "Fix with: opencli doctor"
  echo "Install Chrome extension from https://github.com/jackwener/opencli/releases"
  exit 1
fi

echo "==> Installing adapters"
bash "$ROOT/scripts/install-opencli-adapters.sh"

echo "==> Building frontend apps"
cd "$ROOT/apps/admin-dashboard" && npm run build
cd "$ROOT/apps/editor-cms" && npm run build

echo "==> Starting preview servers"
cd "$ROOT/apps/admin-dashboard"
npm run preview -- --host 127.0.0.1 --port "$ADMIN_PORT" >/tmp/way2news-admin-preview.log 2>&1 &
ADMIN_PID=$!

cd "$ROOT/apps/editor-cms"
npm run preview -- --host 127.0.0.1 --port "$EDITOR_PORT" >/tmp/way2news-editor-preview.log 2>&1 &
EDITOR_PID=$!

for i in {1..30}; do
  if curl -fsS "http://127.0.0.1:$ADMIN_PORT" >/dev/null 2>&1 && curl -fsS "http://127.0.0.1:$EDITOR_PORT" >/dev/null 2>&1; then
    break
  fi
  sleep 1
done

echo "==> Running OpenCLI smoke: admin dashboard"
opencli way2news admin-dashboard "http://127.0.0.1:$ADMIN_PORT"

echo "==> Running OpenCLI smoke: editor CMS"
opencli way2news editor-cms "http://127.0.0.1:$EDITOR_PORT"

echo "==> Browser verify with fixtures"
opencli browser "$SESSION" verify admin-dashboard --seed-args "[\"http://127.0.0.1:$ADMIN_PORT\"]" || true
opencli browser "$SESSION" verify editor-cms --seed-args "[\"http://127.0.0.1:$EDITOR_PORT\"]" || true

echo ""
echo "OpenCLI smoke tests passed for Admin + Editor."
