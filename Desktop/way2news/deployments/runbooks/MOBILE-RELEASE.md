# Mobile Release Evidence

No mobile build is production-approved solely because it compiles. The release
manager must attach the evidence below to the release record.

## Required configuration

- Firebase Android and iOS apps match the production bundle identifiers.
- APNs authentication key is stored in Firebase; no key is committed.
- Android upload keystore and Apple signing assets are held in the CI secret
  store with named owners and a tested rotation/recovery process.
- `FIREBASE_ENABLED=true` and `CRASH_REPORTING_ENABLED=true` are used only for
  configured signed candidates.
- Crash collection remains off until the user consent preference is true.

## Signed candidate matrix

- [ ] Android clean install on oldest supported OS
- [ ] Android upgrade from the previous production version
- [ ] iOS clean install on oldest supported OS
- [ ] iOS upgrade from the previous production version
- [ ] Login, onboarding, feed, search, Saved, comments, Alerts, and settings
- [ ] Foreground, background, and terminated notification delivery
- [ ] Notification tap opens the exact `/article/:id` story
- [ ] Token rotation updates `POST /v1/users/me/device-tokens`
- [ ] Staged non-fatal and fatal crashes are symbolicated without sensitive data
- [ ] Accessibility smoke with screen reader and 200% text

Record device model, OS, app version/build, artifact SHA-256, tester, timestamp,
and pass/fail evidence for every row. A missing row blocks distribution.

## Distribution

Android candidates are created by the protected `Mobile Release Candidate`
workflow. It fails if signing or Firebase configuration is absent, generates an
obfuscated signed APK, records its SHA-256 in release notes, uploads symbols,
and distributes only to the configured Firebase tester groups.

iOS distribution remains blocked until the Apple team, provisioning profile,
export options, and protected CI signing mechanism are supplied. Do not use a
personal development signature as release evidence.

## Rollback

1. Stop tester or store rollout.
2. Disable push sending for the affected app version at the notification
   service; do not revoke unrelated device tokens.
3. Re-distribute the last signed artifact by its recorded SHA-256.
4. Disable crash collection with the build flag if the SDK is implicated.
5. Preserve current and previous signing credentials during rotation.
