# Phase 8 Account And Authentication Contract Gaps

Date: 2026-07-27

Implemented capabilities:

- Sign-in uses the existing email OTP authentication contract.
- OTP verification, resend, duplicate-submit prevention, attempt display,
  expiry display, and platform one-time-code autofill hints are implemented in
  the account flow.
- Language, district, interests, theme, and notification preferences are
  reachable from profile/settings and reflect saved local preferences.

Known gaps not changed in Phase 8:

- The current authentication repository accepts `email` for OTP send/verify.
  Phone-number OTP formatting and submission require a backend contract change
  and were not implemented without approval.
- Privacy and support screens remain in-app summaries/contact paths. They are
  labeled as current controls/support information, not final legal policy text.
- Preference synchronization for language, district, interests, and
  notification settings remains local unless a backend sync contract is added.
