# Way2News Reporter App

Field reporter desk for filing stories, managing assignments, and tracking performance.

## Production configuration

| Build | API URL |
|-------|---------|
| Debug | `http://localhost:8081/v1` |
| Release | `https://api.way2news.com/v1` |

Override with `--dart-define=API_BASE_URL=https://staging-api.way2news.com/v1`.

## Auth

- Email + OTP via user-service (`/auth/otp/send`, `/auth/otp/verify`)
- Tokens stored in `flutter_secure_storage`
- Auto refresh on 401

## Run locally

```bash
cd apps/flutter_reporter
flutter pub get
flutter run -d macos
# or with explicit local API:
flutter run --dart-define=API_BASE_URL=http://localhost:8081/v1
```

## Release build

```bash
flutter build apk --release --dart-define=API_BASE_URL=https://api.way2news.com/v1
npm run distribute:flutter-reporter   # Firebase App Distribution
```

## Architecture

```
lib/
├── main.dart / app.dart
├── core/
│   ├── constants/     # API URLs, storage keys
│   ├── network/       # Dio, auth interceptors, connectivity
│   ├── storage/       # Secure tokens + preferences
│   ├── features/
│   │   ├── auth/      # OTP login flow
│   │   └── reporter/  # API client, providers, models
│   ├── router/
│   └── theme/
└── features/reporter/presentation/screens.dart
```

## Notes

- **Assignments** are local (no backend endpoint yet); stories sync to content-service.
- **Submit for review** saves draft to content-service; editors publish from CMS.
- **Debug fallback**: demo seed data shown when API is unreachable.
- **Release**: errors surfaced to UI; no silent `.catchError`.
