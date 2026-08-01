# Android Signing and Build Checklist

Document: beta/SIGNING_AND_BUILD_CHECKLIST.md  
Status: **PENDING OPERATOR ACTION** — no production-signed artifacts exist  
Commit baseline: b223f50 (RC1)  
Date: 2026-08-01

---

## Current State

| App | Signing state | Artifact |
|-----|---------------|---------|
| `flutter_user` | `key.properties` replaced with placeholder values. Release build will fail until real keystore is provisioned. | Not yet built |
| `flutter_reporter` | `key.properties` absent. `build.gradle.kts` now throws `GradleException` when absent for release builds. | Not yet built |

**No production-signed APK or AAB currently exists.**

---

## Step 1 — Generate Production Upload Keystores

Run once per app. Store output in a secure secrets manager immediately — **a lost keystore permanently prevents future updates to the Play Store listing**.

### flutter_user keystore
```bash
keytool -genkey -v \
  -keystore /path/to/secure/storage/flutter_user-upload-keystore.jks \
  -keyalg RSA -keysize 2048 -validity 10000 \
  -alias upload \
  -dname "CN=<your-org>, OU=Mobile, O=<your-org>, L=<city>, S=<state>, C=IN"
```

### flutter_reporter keystore
```bash
keytool -genkey -v \
  -keystore /path/to/secure/storage/flutter_reporter-upload-keystore.jks \
  -keyalg RSA -keysize 2048 -validity 10000 \
  -alias upload \
  -dname "CN=<your-org>, OU=Mobile, O=<your-org>, L=<city>, S=<state>, C=IN"
```

**Backup each JKS file and its passwords in a hardware-secured secrets manager (AWS Secrets Manager, Google Cloud Secret Manager, or equivalent).** Play Store enrollment is permanent — you cannot change the upload key without re-registering the app.

---

## Step 2 — Create `key.properties` Files (gitignored)

### flutter_user
```bash
# File: apps/flutter_user/android/key.properties
storePassword=<STORE_PASSWORD>
keyPassword=<KEY_PASSWORD>
keyAlias=upload
storeFile=<ABSOLUTE_PATH>/flutter_user-upload-keystore.jks
```

Copy from `apps/flutter_user/android/key.properties.example` and fill in real values.

### flutter_reporter
```bash
# File: apps/flutter_reporter/android/key.properties
storePassword=<STORE_PASSWORD>
keyPassword=<KEY_PASSWORD>
keyAlias=upload
storeFile=<ABSOLUTE_PATH>/flutter_reporter-upload-keystore.jks
```

Copy from `apps/flutter_reporter/android/key.properties.example` and fill in real values.

**Verify these files are NOT tracked by git:**
```bash
git status apps/flutter_user/android/key.properties   # must show "ignored"
git status apps/flutter_reporter/android/key.properties  # must show "ignored"
```

---

## Step 3 — Build Signed Release App Bundles

App Bundles (AAB) are required for Play Store submission. APKs are acceptable for direct sideloading in closed-beta.

### flutter_user
```bash
cd apps/flutter_user
flutter build appbundle --release \
  --dart-define=FIREBASE_ENABLED=true \
  --dart-define=CRASH_REPORTING_ENABLED=true \
  --dart-define=API_BASE_URL=https://api.<YOUR_DOMAIN>/v1

# For sideloading (closed-beta without Play Store):
flutter build apk --release \
  --dart-define=FIREBASE_ENABLED=true \
  --dart-define=CRASH_REPORTING_ENABLED=true \
  --dart-define=API_BASE_URL=https://api.<YOUR_DOMAIN>/v1
```

### flutter_reporter
```bash
cd apps/flutter_reporter
flutter build appbundle --release

# For sideloading:
flutter build apk --release
```

---

## Step 4 — Verify Signing Certificate

After build, verify each artifact is NOT signed with the debug certificate:

```bash
# For AAB:
cd apps/flutter_user
keytool -printcert -jarfile build/app/outputs/bundle/release/app-release.aab

# For APK:
keytool -printcert -jarfile build/app/outputs/flutter-apk/app-release.apk
```

Confirm:
- Owner matches your organization (not `CN=Android Debug`)
- Fingerprint matches the keystore you generated in Step 1

---

## Step 5 — Verify Application ID and Version

```bash
# flutter_user APK
cd apps/flutter_user
aapt dump badging build/app/outputs/flutter-apk/app-release.apk | grep -E "package:|versionCode|versionName"

# flutter_reporter APK
cd apps/flutter_reporter
aapt dump badging build/app/outputs/flutter-apk/app-release.apk | grep -E "package:|versionCode|versionName"
```

Expected:
- `flutter_user` application ID: `com.way2news.flutter_user` (update if brand changed)
- `flutter_reporter` application ID: `com.way2news.flutter_reporter` (update if brand changed)
- `versionCode=1`, `versionName=1.0.0` (RC1)

---

## Step 6 — Record SHA-256 Checksums

```bash
shasum -a 256 apps/flutter_user/build/app/outputs/bundle/release/app-release.aab
shasum -a 256 apps/flutter_reporter/build/app/outputs/bundle/release/app-release.aab

# For APK distribution:
shasum -a 256 apps/flutter_user/build/app/outputs/flutter-apk/app-release.apk
shasum -a 256 apps/flutter_reporter/build/app/outputs/flutter-apk/app-release.apk
```

Record these checksums in `REAL_DEVICE_RESULTS.md` before distributing artifacts.

---

## Step 7 — Upload to Play Console Internal Testing Track (if using Play Store)

1. Log in to [Google Play Console](https://play.google.com/console)
2. Select app → Production → Closed testing → Internal testing
3. Upload the signed `app-release.aab`
4. Add beta tester email addresses
5. Publish the testing track release

**Do not upload to Open testing or Production track at this stage.**

---

## CI / CD Secret Configuration

For automated builds, provide signing credentials as CI secrets rather than checked-in files:

```yaml
# Example GitHub Actions secret names:
# FLUTTER_USER_KEYSTORE_BASE64   — base64-encoded JKS file
# FLUTTER_USER_KEY_ALIAS
# FLUTTER_USER_KEY_PASSWORD
# FLUTTER_USER_STORE_PASSWORD

# FLUTTER_REPORTER_KEYSTORE_BASE64
# FLUTTER_REPORTER_KEY_ALIAS
# FLUTTER_REPORTER_KEY_PASSWORD
# FLUTTER_REPORTER_STORE_PASSWORD
```

Decode and write `key.properties` in the CI pipeline before running the build step:

```bash
echo "$FLUTTER_USER_KEYSTORE_BASE64" | base64 -d > apps/flutter_user/android/upload-keystore.jks
cat > apps/flutter_user/android/key.properties << EOF
storePassword=$FLUTTER_USER_STORE_PASSWORD
keyPassword=$FLUTTER_USER_KEY_PASSWORD
keyAlias=$FLUTTER_USER_KEY_ALIAS
storeFile=$(pwd)/apps/flutter_user/android/upload-keystore.jks
EOF
```

---

## Completion Criteria

- [ ] `flutter_user` production keystore generated and securely stored
- [ ] `flutter_reporter` production keystore generated and securely stored
- [ ] `key.properties` files created for both apps (gitignored, never committed)
- [ ] `flutter_user` release AAB built, signing certificate verified (not debug)
- [ ] `flutter_reporter` release AAB built, signing certificate verified (not debug)
- [ ] SHA-256 checksums recorded for all distributable artifacts
- [ ] Keystores backed up in secret manager
