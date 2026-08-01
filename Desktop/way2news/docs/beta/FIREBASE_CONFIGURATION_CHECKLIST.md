# Firebase Configuration Checklist

Document: beta/FIREBASE_CONFIGURATION_CHECKLIST.md  
Status: **PENDING OPERATOR ACTION** — Firebase not configured  
Commit baseline: b223f50 (RC1)  
Date: 2026-08-01

---

## Current State

| Feature | Status |
|---------|--------|
| Firebase Core | Disabled — `google-services.json` absent from both apps |
| FCM push delivery | Disabled — `FIREBASE_ENABLED` dart-define is `false` by default |
| Crashlytics | Disabled — `CRASH_REPORTING_ENABLED` dart-define is `false` by default |
| Background handler | Registered at `MobileServices.firebaseMessagingBackgroundHandler` — will activate when Firebase is configured |
| Backend push delivery | Disabled — `FIREBASE_SERVICE_ACCOUNT_KEY` not set in `notification-service` |

The app launches and functions normally without Firebase. Firebase features are fail-closed: initialization failure is caught and logged; the app does not crash or show a blank screen.

---

## Step 1 — Create Firebase Project

1. Go to [Firebase Console](https://console.firebase.google.com)
2. Click **Add project**
3. Project name: `<your-app-name>-production` (do NOT reuse any development project)
4. Enable Google Analytics (recommended for FCM delivery metrics)
5. Record the **Project ID** — you will need it in later steps

**Create a separate project for staging/beta** (recommended): `<your-app-name>-staging`

---

## Step 2 — Register Reader App (flutter_user)

1. Firebase Console → your project → **Add app** → Android
2. Android package name: `com.way2news.flutter_user` (update if brand/ID changed)
3. App nickname: `Reader App`
4. Debug signing certificate SHA-1: leave empty for now (add production cert SHA-1 after signing)
5. Click **Register app**
6. Download `google-services.json`
7. Place the file at: `apps/flutter_user/android/app/google-services.json`
   - This path is already gitignored via `**/google-services.json` in `apps/flutter_user/.gitignore`
   - **Never commit this file**

---

## Step 3 — Register Reporter App (flutter_reporter)

1. Firebase Console → same project → **Add app** → Android
2. Android package name: `com.way2news.flutter_reporter` (update if brand/ID changed)
3. App nickname: `Reporter App`
4. Download `google-services.json`
5. Place the file at: `apps/flutter_reporter/android/app/google-services.json`
   - This path is now gitignored via `**/google-services.json` added to `apps/flutter_reporter/.gitignore`
   - **Never commit this file**

---

## Step 4 — Enable Firebase Cloud Messaging (FCM)

FCM is enabled by default in all Firebase projects. No additional console action required.

To verify:
- Firebase Console → your project → **Cloud Messaging** tab
- Confirm "Firebase Cloud Messaging API (V1)" is enabled

---

## Step 5 — Generate Backend Service Account Key

The `notification-service` backend needs a service account key to send push notifications via FCM.

1. Firebase Console → Project settings (gear icon) → **Service accounts** tab
2. Click **Generate new private key**
3. Download the JSON file
4. **Store the JSON key as a CI/infrastructure secret** — never commit it
5. Encode for environment variable:
   ```bash
   base64 -i firebase-service-account.json | tr -d '\n'
   ```
6. Set in `notification-service` environment:
   ```
   FIREBASE_SERVICE_ACCOUNT_KEY=<base64-encoded-json>
   # OR: set the file path
   FIREBASE_SERVICE_ACCOUNT_KEY_FILE=/run/secrets/firebase-sa.json
   ```

---

## Step 6 — Enable Crashlytics

1. Firebase Console → **Crashlytics** (left nav)
2. Click **Set up Crashlytics**
3. Select the reader app (`com.way2news.flutter_user`)
4. Follow the console setup wizard (no additional code changes needed — app is already wired)
5. Repeat for reporter app if Firebase is added to `flutter_reporter`

To trigger a test crash and verify Crashlytics receipt:
- Build with `--dart-define=CRASH_REPORTING_ENABLED=true`
- In the app, locate the Crashlytics test button (Settings → About → Developer → Test Crash)
- Confirm event appears in Firebase Console → Crashlytics within ~5 minutes

---

## Step 7 — Build with Firebase Enabled

After placing `google-services.json` and configuring the backend service account:

```bash
# Reader app — with Firebase enabled
cd apps/flutter_user
flutter build apk --release \
  --dart-define=FIREBASE_ENABLED=true \
  --dart-define=CRASH_REPORTING_ENABLED=true \
  --dart-define=API_BASE_URL=https://api.<YOUR_DOMAIN>/v1

# Reporter app — currently no Firebase integration; no dart-define needed
cd apps/flutter_reporter
flutter build apk --release
```

---

## Step 8 — Verify FCM Token Registration

FCM tokens are registered in `user-service` via the device-tokens module. Verify the flow:

1. Launch the reader app on a device with `FIREBASE_ENABLED=true`
2. Grant notification permission when prompted
3. Check `user-service` logs for a token registration event:
   ```
   event: device_token_registered, userId: <id>
   ```
4. In Firebase Console → Cloud Messaging → **Send test message**
5. Enter the device token from step 3
6. Verify the notification appears on the device

---

## Step 9 — Test Notification Delivery States

Test all three delivery states manually before beta:

| State | Method | Expected result |
|-------|--------|-----------------|
| Foreground | App open, send FCM | Notification handled by `onMessage` listener; show in-app banner |
| Background | App backgrounded, send FCM | Notification appears in system tray |
| Terminated | Force-stop app, send FCM | Notification appears in tray; opening navigates to correct article |

---

## Step 10 — Token Rotation and Logout

Verify token lifecycle behavior:

- [ ] Token registered on first launch after permission granted
- [ ] Token refreshed when FCM rotates it (`onTokenRefresh` stream handled)
- [ ] Token deleted/deactivated when user logs out
- [ ] No duplicate token records for same user after reinstall

---

## Operator Checklist Summary

| Action | Owner | Done |
|--------|-------|------|
| Create Firebase project (production) | Operator | [ ] |
| Create Firebase project (staging/beta) | Operator | [ ] |
| Register reader Android app; download `google-services.json` | Operator | [ ] |
| Place `google-services.json` in `apps/flutter_user/android/app/` | Operator | [ ] |
| Register reporter Android app; download `google-services.json` | Operator | [ ] |
| Place `google-services.json` in `apps/flutter_reporter/android/app/` | Operator | [ ] |
| Generate backend service account key | Operator | [ ] |
| Store service account key as CI/infra secret | Operator | [ ] |
| Set `FIREBASE_SERVICE_ACCOUNT_KEY` in `notification-service` env | Operator | [ ] |
| Enable Crashlytics for reader app | Operator | [ ] |
| Build reader app with `FIREBASE_ENABLED=true` | Engineer | [ ] |
| Verify FCM token registration on device | QA | [ ] |
| Verify notification in foreground, background, terminated states | QA | [ ] |
| Verify Crashlytics test event in Firebase Console | QA | [ ] |
| Verify token deletion on logout | QA | [ ] |
