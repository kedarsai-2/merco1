#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
OPENCLI_HOME="${OPENCLI_HOME:-$HOME/.opencli}"
TARGET_CLIS="$OPENCLI_HOME/clis/way2news"
TARGET_SITES="$OPENCLI_HOME/sites/way2news"

mkdir -p "$TARGET_CLIS" "$TARGET_SITES/verify"

echo "==> Installing Way2News OpenCLI adapters"
cp "$ROOT/opencli/clis/way2news/"*.js "$TARGET_CLIS/"
cp "$ROOT/opencli/sites/way2news/notes.md" "$TARGET_SITES/"
cp "$ROOT/opencli/sites/way2news/verify/"*.json "$TARGET_SITES/verify/"

echo "Installed:"
ls -1 "$TARGET_CLIS"
echo ""
echo "Run: opencli list | rg way2news"
