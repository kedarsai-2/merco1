#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"

echo "==> Verifying Flutter User app"
cd "$ROOT/apps/flutter_user"
flutter pub get
flutter analyze
flutter test

echo "==> Verifying Flutter Reporter app"
cd "$ROOT/apps/flutter_reporter"
flutter pub get
flutter analyze
flutter test

echo "==> Verifying Flutter User golden tests"
cd "$ROOT/apps/flutter_user"
flutter test test/golden

echo "==> Verifying Admin Dashboard"
cd "$ROOT/apps/admin-dashboard"
npm ci
npm run build
npm test

echo "==> Verifying Editor CMS"
cd "$ROOT/apps/editor-cms"
npm ci
npm run build
npm test

echo ""
echo "All frontend apps passed analyze/build/test."
