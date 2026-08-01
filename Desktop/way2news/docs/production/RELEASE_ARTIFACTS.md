# NexVaani — Release Artifacts

**Updated:** 2026-08-01

---

## Debug Builds (this pass)

| App | Application ID | File | Signing |
|---|---|---|---|
| NexVaani Reader | com.nexvaani.reader | `apps/flutter_user/build/app/outputs/flutter-apk/app-debug.apk` | Android Debug Certificate |
| NexVaani Reporter | com.nexvaani.reporter | `apps/flutter_reporter/build/app/outputs/flutter-apk/app-debug.apk` | Android Debug Certificate |

Debug builds confirmed: `com.nexvaani.reader` in merged manifest, label `NexVaani`.

## Release Builds

**Status: BLOCKED_BY_OPERATOR**

No production-signed release AABs or APKs have been built. No checksums exist.
Release builds require operator to supply keystores and set `android/key.properties` or CI secrets.

When release builds are produced, record:

| Field | Reader | Reporter |
|---|---|---|
| Filename | — | — |
| Application ID | com.nexvaani.reader | com.nexvaani.reporter |
| versionName | — | — |
| versionCode | — | — |
| File size | — | — |
| SHA-256 | — | — |
| Signed with | — | — |
| Certificate fingerprint | — | — |

Signing instructions: see `docs/production/OPERATOR_ACTIONS.md` § OA-1.
