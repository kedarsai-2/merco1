#!/usr/bin/env bash
# Regression guard: fail if old brand identifiers appear in production paths.
# Historical docs, node_modules, build/ and .git are excluded.
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "$0")/.." && pwd)"
FAILED=0

check_pattern() {
  local pattern="$1"
  local description="$2"
  local results
  results=$(grep -rn \
    --include="*.dart" --include="*.kt" --include="*.gradle" --include="*.gradle.kts" \
    --include="*.plist" --include="*.pbxproj" --include="*.xcconfig" \
    --include="*.ts" --include="*.tsx" --include="*.json" --include="*.yaml" \
    --include="*.yml" --include="*.xml" --include="*.arb" --include="*.rc" \
    -e "$pattern" \
    "$REPO_ROOT" \
    --exclude-dir=node_modules \
    --exclude-dir=build \
    --exclude-dir=.git \
    --exclude-dir=.dart_tool \
    --exclude-dir=docs \
    --exclude-dir=ios/Pods \
    --exclude="*.lock" \
    --exclude="package-lock.json" \
    2>/dev/null || true)

  if [[ -n "$results" ]]; then
    echo "FAIL: Old brand pattern '$pattern' ($description) found in production paths:"
    echo "$results" | head -20
    FAILED=1
  fi
}

check_pattern "com\.way2news\." "old Android/iOS package ID"
check_pattern "\"name\": \"Way2News\"" "old app name in JSON"
check_pattern "android:label=\"Way2News\"" "old Android label"
check_pattern "Way2News" "old brand name in code/config (warnings)"
check_pattern "@reporter\.way2news" "old reporter email domain default"

if [[ $FAILED -ne 0 ]]; then
  echo ""
  echo "Brand regression check FAILED. Replace all old-brand occurrences before merging."
  exit 1
else
  echo "Brand regression check PASSED — no old identifiers found in production paths."
fi
