#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
APP_DIR="$ROOT/apps/flutter_reporter"
APK_PATH="${APK_PATH:-$APP_DIR/build/app/outputs/flutter-apk/app-release.apk}"
GROUPS="${FIREBASE_GROUPS:-reporters,qa}"
RELEASE_NOTES="${RELEASE_NOTES:-Way2News Reporter build $(date -u +%Y-%m-%dT%H:%M:%SZ)}"

if ! command -v firebase >/dev/null 2>&1; then
  echo "firebase CLI not found. Install: npm install -g firebase-tools"
  exit 1
fi

echo "==> Building Flutter Reporter release APK"
cd "$APP_DIR"
flutter pub get
flutter build apk --release \
  --dart-define=API_BASE_URL="${API_BASE_URL:-https://api.way2news.com/v1}"

if [[ ! -f "$APK_PATH" ]]; then
  echo "APK not found at $APK_PATH"
  exit 1
fi

APP_ID="${FIREBASE_ANDROID_APP_ID_REPORTER:-}"
if [[ -z "$APP_ID" || "$APP_ID" == YOUR_REPORTER_ANDROID_APP_ID ]]; then
  echo "Set FIREBASE_ANDROID_APP_ID_REPORTER before distributing."
  exit 1
fi

echo "==> Distributing to Firebase App Distribution"
firebase appdistribution:distribute "$APK_PATH" \
  --app "$APP_ID" \
  --groups "$GROUPS" \
  --release-notes "$RELEASE_NOTES"

echo "Distributed: $APK_PATH"
