#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
APP_DIR="$ROOT/apps/flutter_user"
CONFIG="${FIREBASE_DIST_CONFIG:-$ROOT/infra/firebase/appdistribution.local.json}"
APK_PATH="${APK_PATH:-$APP_DIR/build/app/outputs/flutter-apk/app-release.apk}"
SYMBOLS_DIR="${SYMBOLS_DIR:-$APP_DIR/build/symbols/flutter-user}"
GROUPS="${FIREBASE_GROUPS:-qa,editors}"
RELEASE_NOTES="${RELEASE_NOTES:-Way2News User build $(date -u +%Y-%m-%dT%H:%M:%SZ)}"

: "${API_BASE_URL:?Set the production HTTPS API_BASE_URL}"

if ! command -v firebase >/dev/null 2>&1; then
  echo "firebase CLI not found. Install: npm install -g firebase-tools"
  exit 1
fi

for required_file in \
  "$APP_DIR/android/key.properties" \
  "$APP_DIR/android/app/google-services.json"; do
  if [[ ! -f "$required_file" ]]; then
    echo "Required signed-release configuration missing: $required_file"
    exit 1
  fi
done

echo "==> Building Flutter User release APK"
cd "$APP_DIR"
flutter pub get
flutter build apk --release \
  --obfuscate \
  --split-debug-info="$SYMBOLS_DIR" \
  --dart-define=API_BASE_URL="$API_BASE_URL" \
  --dart-define=FIREBASE_ENABLED=true \
  --dart-define=CRASH_REPORTING_ENABLED=true

if [[ ! -f "$APK_PATH" ]]; then
  echo "APK not found at $APK_PATH"
  exit 1
fi

APP_ID="${FIREBASE_ANDROID_APP_ID_USER:-}"
if [[ -z "$APP_ID" && -f "$CONFIG" ]]; then
  APP_ID="$(CONFIG="$CONFIG" python3 - <<'PY'
import json, pathlib, os
cfg = pathlib.Path(os.environ.get('CONFIG', ''))
if cfg.exists():
    data = json.loads(cfg.read_text())
    print(data['appDistribution']['apps']['way2news-user-android']['appId'])
PY
)"
fi

if [[ -z "$APP_ID" || "$APP_ID" == YOUR_ANDROID_APP_ID ]]; then
  echo "Set FIREBASE_ANDROID_APP_ID_USER or infra/firebase/appdistribution.local.json"
  exit 1
fi

ARTIFACT_SHA256="$(shasum -a 256 "$APK_PATH" | awk '{print $1}')"
echo "Artifact SHA-256: $ARTIFACT_SHA256"

echo "==> Distributing to Firebase App Distribution"
firebase appdistribution:distribute "$APK_PATH" \
  --app "$APP_ID" \
  --groups "$GROUPS" \
  --release-notes "$RELEASE_NOTES | sha256=$ARTIFACT_SHA256"

echo "==> Uploading obfuscated Dart symbols"
firebase crashlytics:symbols:upload \
  --app="$APP_ID" \
  "$SYMBOLS_DIR"

echo "Distributed: $APK_PATH"
