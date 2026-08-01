# NexVaani — Store Submission Checklist

**Status:** NOT_READY  
All items marked BLOCKED_BY_OPERATOR require operator action before store submission.

Store submission must NOT proceed without an explicit GO from the release decision in `docs/production/FINAL_RELEASE_DECISION.md`.

---

## Google Play — NexVaani Reader (`com.nexvaani.reader`)

### App Identity

| # | Item | Status |
|---|---|---|
| P-01 | App title: "NexVaani" | Ready — set in AndroidManifest (android:label) |
| P-02 | Short description (≤ 80 chars) drafted | BLOCKED_BY_OPERATOR |
| P-03 | Full description (≤ 4000 chars) drafted | BLOCKED_BY_OPERATOR |
| P-04 | Category: News & Magazines | BLOCKED_BY_OPERATOR (console setting) |
| P-05 | Content rating questionnaire completed | BLOCKED_BY_OPERATOR |
| P-06 | Target SDK ≥ 33 (Play requirement 2024+) | PASS — check build.gradle.kts |

### Assets

| # | Item | Status |
|---|---|---|
| P-10 | App icon 512×512 PNG (no alpha for Play) | BLOCKED_BY_OPERATOR |
| P-11 | Feature graphic 1024×500 PNG | BLOCKED_BY_OPERATOR |
| P-12 | Screenshots: phone (min 2, max 8, each ≥ 320px) | BLOCKED_BY_OPERATOR |
| P-13 | Screenshots: tablet 7" and 10" (optional but recommended) | BLOCKED_BY_OPERATOR |

### Build

| # | Item | Status |
|---|---|---|
| P-20 | Release AAB built and signed with production upload key | BLOCKED_BY_OPERATOR |
| P-21 | versionCode incremented from last published version | BLOCKED_BY_OPERATOR |
| P-22 | Application ID is `com.nexvaani.reader` | PASS |
| P-23 | `android:debuggable` absent from release manifest | PASS |
| P-24 | AAB passes Play's pre-launch report (no BLOCKER issues) | BLOCKED_BY_OPERATOR |

### Policy & Legal

| # | Item | Status |
|---|---|---|
| P-30 | Privacy Policy URL live and reachable | BLOCKED_BY_OPERATOR |
| P-31 | Privacy Policy URL entered in Play Console | BLOCKED_BY_OPERATOR |
| P-32 | Data safety section completed (what data is collected) | BLOCKED_BY_OPERATOR |
| P-33 | Target audience does not include under-13 | BLOCKED_BY_OPERATOR (confirm in console) |
| P-34 | Account deletion option disclosed and working | PASS — in-app flow exists |

---

## Google Play — NexVaani Reporter (`com.nexvaani.reporter`)

All items mirror Reader above. Additional item:

| # | Item | Status |
|---|---|---|
| R-01 | App title: "NexVaani Reporter" | Ready |
| R-02 | Restrict to internal / closed testing track initially | BLOCKED_BY_OPERATOR |

---

## Apple App Store — NexVaani Reader (`com.nexvaani.reader`)

### App Identity

| # | Item | Status |
|---|---|---|
| A-01 | App name in App Store Connect: "NexVaani" | BLOCKED_BY_OPERATOR |
| A-02 | Bundle ID registered: `com.nexvaani.reader` | BLOCKED_BY_OPERATOR |
| A-03 | Subtitle (≤ 30 chars) drafted | BLOCKED_BY_OPERATOR |
| A-04 | Description (≤ 4000 chars) drafted | BLOCKED_BY_OPERATOR |
| A-05 | Keywords (≤ 100 chars) drafted | BLOCKED_BY_OPERATOR |
| A-06 | Category: News | BLOCKED_BY_OPERATOR |
| A-07 | Age rating: 4+ (or appropriate) | BLOCKED_BY_OPERATOR |

### Assets

| # | Item | Status |
|---|---|---|
| A-10 | App icon 1024×1024 PNG (no alpha) | BLOCKED_BY_OPERATOR |
| A-11 | Screenshots for iPhone 6.5" and 5.5" | BLOCKED_BY_OPERATOR |
| A-12 | Screenshots for iPad 12.9" (if iPad supported) | BLOCKED_BY_OPERATOR |

### Build

| # | Item | Status |
|---|---|---|
| A-20 | IPA built with Distribution certificate | BLOCKED_BY_OPERATOR |
| A-21 | Provisioning profile: App Store Distribution | BLOCKED_BY_OPERATOR |
| A-22 | CFBundleVersion (build number) incremented | BLOCKED_BY_OPERATOR |
| A-23 | CFBundleShortVersionString (version string) set | BLOCKED_BY_OPERATOR |
| A-24 | App passes App Store Connect validation (Transporter / Xcode Organizer) | BLOCKED_BY_OPERATOR |

### Policy & Legal

| # | Item | Status |
|---|---|---|
| A-30 | Privacy Policy URL live and entered in App Store Connect | BLOCKED_BY_OPERATOR |
| A-31 | Privacy nutrition labels (data collection declarations) completed | BLOCKED_BY_OPERATOR |
| A-32 | App does not use private APIs | PASS |
| A-33 | App does not collect data beyond declared use | PASS — no undeclared tracking |

---

## Apple App Store — NexVaani Reporter (`com.nexvaani.reporter`)

All items mirror Reader above with bundle ID `com.nexvaani.reporter`.

---

## Release Track Recommendation

1. **Internal testing** (Play internal track / TestFlight internal) — team only.
2. **Closed beta** (Play closed track / TestFlight external group, max 10,000) — beta users.
3. **Open beta** (Play open track / TestFlight public link) — after 2 weeks stable.
4. **Production** (staged rollout 10% → 50% → 100%) — after PRODUCTION GO decision.

Do not submit to open/production tracks until `docs/production/FINAL_RELEASE_DECISION.md` is updated to PRODUCTION: GO.
