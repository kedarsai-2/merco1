# Firebase App Distribution

Copy this template and fill in your Firebase project values.

```bash
cp infra/firebase/appdistribution.json infra/firebase/appdistribution.local.json
# Edit app IDs and project number
export GOOGLE_APPLICATION_CREDENTIALS=/path/to/service-account.json
```

## Distribute builds

```bash
# User app (Android APK)
npm run distribute:flutter-user

# Reporter app (Android APK)
npm run distribute:flutter-reporter
```

Requires:
- [Firebase CLI](https://firebase.google.com/docs/cli): `npm install -g firebase-tools`
- `firebase login` or service account JSON
- Android release build artifacts

## CI

Set these secrets in GitHub Actions:
- `FIREBASE_TOKEN` or `GOOGLE_APPLICATION_CREDENTIALS`
- `FIREBASE_ANDROID_APP_ID_USER`
- `FIREBASE_ANDROID_APP_ID_REPORTER`
