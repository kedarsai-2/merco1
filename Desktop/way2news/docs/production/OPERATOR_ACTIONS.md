# NexVaani — Operator Actions Required

**Status:** All items below are BLOCKED_BY_OPERATOR. Repository work is complete.

---

## OA-1: Production Keystores (BLOCKER for release builds)

Generate **two separate** upload keystores — one per application:

```bash
# NexVaani Reader
keytool -genkey -v \
  -keystore nexvaani-reader-upload.keystore \
  -alias nexvaani-reader-upload \
  -keyalg RSA -keysize 4096 -validity 10000 \
  -dname "CN=NexVaani Reader, OU=Mobile, O=NexVaani, C=IN"

# NexVaani Reporter
keytool -genkey -v \
  -keystore nexvaani-reporter-upload.keystore \
  -alias nexvaani-reporter-upload \
  -keyalg RSA -keysize 4096 -validity 10000 \
  -dname "CN=NexVaani Reporter, OU=Mobile, O=NexVaani, C=IN"
```

Store keystores in a secure vault (never in the repository).

Create `android/key.properties` for each app (gitignored) or set CI secrets:
```
storeFile=/path/to/keystore.keystore
storePassword=<vault-managed>
keyAlias=nexvaani-reader-upload
keyPassword=<vault-managed>
```

CI variables needed: `READER_KEYSTORE_BASE64`, `READER_KEY_ALIAS`, `READER_KEY_PASSWORD`, `READER_STORE_PASSWORD` (and equivalent for reporter).

## OA-2: Firebase Console Registration (BLOCKER for push / Crashlytics)

1. Create a Firebase project (or use an existing one).
2. Register Android app with package `com.nexvaani.reader`; download `google-services.json` → `apps/flutter_user/android/app/google-services.json`.
3. Register Android app with package `com.nexvaani.reporter`; download `google-services.json` → `apps/flutter_reporter/android/app/google-services.json`.
4. Register iOS app with bundle `com.nexvaani.reader`; download `GoogleService-Info.plist` → `apps/flutter_user/ios/Runner/GoogleService-Info.plist`.
5. Register iOS app with bundle `com.nexvaani.reporter`; download `GoogleService-Info.plist` → `apps/flutter_reporter/ios/Runner/GoogleService-Info.plist`.
6. Enable Cloud Messaging and Crashlytics in the console.
7. Download Firebase Admin SDK service-account JSON; store in CI secrets as `FIREBASE_SERVICE_ACCOUNT_JSON`; set `FIREBASE_CREDENTIALS_PATH` in backend environment.

Files are gitignored and must not be committed.

## OA-3: SMTP / Email Provider (BLOCKER for OTP delivery)

Set these environment variables in the backend user-service:
```
OTP_EMAIL_PROVIDER=smtp          # or sendgrid, ses
OTP_EMAIL_HOST=smtp.example.com
OTP_EMAIL_PORT=587
OTP_EMAIL_SECURE=false
OTP_EMAIL_AUTH_USER=your-user
OTP_EMAIL_AUTH_PASS=<vault-managed>
OTP_EMAIL_FROM=noreply@nexvaani.in
```

Verify OTP delivery end-to-end before beta launch.

## OA-4: OTP HMAC Secret (BLOCKER for production per-recipient rate limiting)

Generate a 32-byte random secret and set in user-service:
```
OTP_HMAC_SECRET=$(openssl rand -hex 32)
```

Must be consistent across all user-service instances. Store in vault; rotate only with coordinated deployment.

## OA-5: Beta Backend Environment

Provision:
- PostgreSQL 15+ instance; run `npm run migrate` against a clean database.
- Redis 7+ instance for rate limiting and OTP counters.
- S3-compatible object storage for media.
- HTTPS reverse proxy (nginx/Caddy) with valid TLS certificate.
- DNS record pointing to the beta backend host.
- Set all required environment variables (see `.env.example`).

Run health checks:
```bash
curl -f https://beta-api.nexvaani.in/health/live
curl -f https://beta-api.nexvaani.in/health/ready
```

## OA-6: Legal Pages

Host the following at publicly reachable HTTPS URLs:
- Privacy Policy: `https://nexvaani.in/privacy`
- Terms of Service: `https://nexvaani.in/terms`
- Support/Contact: `https://nexvaani.in/support` or `support@nexvaani.in`
- Account Deletion: in-app flow exists; ensure backend deletion endpoint is exercised.

Set environment variables:
```
PRIVACY_POLICY_URL=https://nexvaani.in/privacy
TERMS_URL=https://nexvaani.in/terms
SUPPORT_EMAIL=support@nexvaani.in
```

Legal text must be reviewed by a qualified legal professional before going live.

## OA-7: Domain Confirmation

Confirm ownership of `nexvaani.in` (or the chosen production domain).
Until confirmed, all URL-bearing environment variables must use `nexvaani.example` or another controlled placeholder.

## OA-8: Physical Device Testing (BLOCKER for production GO)

1. Install the signed beta APK on at least one physical Android device.
2. Execute all 18 journeys in `docs/beta/DEVICE_TEST_MATRIX.md`.
3. For each journey: record device, OS, result, and any defect details.
4. Fix all BLOCKER/HIGH defects; rebuild; retest.
5. Update `docs/production/REAL_DEVICE_ACCEPTANCE.md` with results.

PRODUCTION cannot be GO until all 18 journeys show PASS on real hardware.
