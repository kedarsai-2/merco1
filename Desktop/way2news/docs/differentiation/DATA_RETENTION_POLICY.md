# NexVaani Differentiation — Data Retention Policy

Phase 1 reader-facing differentiators (Trust Card, Why This Story, Local Impact)
introduce a small set of new stores. Retention rules below are intentional and
must not be shortened without a privacy review.

| Data | Store | Retention | Rationale |
|---|---|---|---|
| Article corrections | `article_correction_history` | **Permanent** (append-only) | Readers and auditors must be able to reconstruct every published correction indefinitely. |
| Verification audit | `article_verification_audit` | **Permanent** (append-only) | Trust-state changes are editorial accountability records; never rewrite or purge. |
| Source links | `article_source_links` | Live until the parent article is deleted (**`ON DELETE CASCADE`**) | Evidence is story-scoped; when the article goes, its links go with it. |
| Local impacts | `local_impacts` (+ `local_impact_locations`) | **Archive 90 days after `expires_at`** | Urgency is time-bound; keep a short archive window for dispute/support, then remove. |
| Differentiation analytics | `differentiation_events` | **Anonymize `user_id` after 90 days** (strip / null the column; keep aggregate event rows) | Product metrics without long-lived identity linkage. Event payloads are already PII-sanitized at write time. |
| Feed reasons | *(none)* | **Never persisted** | `feedReason` is computed per response from request filters + article signals. No table, no log of the reason string. |

## Operational notes

- Corrections and verification audit rows are insert-only; application code must not `UPDATE`/`DELETE` them.
- Local-impact archival is a scheduled job (or ops runbook) keyed on `expires_at + 90 days`, not on read-path filtering (reads already hide expired rows).
- Analytics anonymization is a scheduled `UPDATE … SET user_id = NULL WHERE created_at < NOW() - INTERVAL '90 days' AND user_id IS NOT NULL`.
- "Show fewer" suppressed category slugs live on the user profile (`suppressed_category_slugs`) and follow normal account deletion / preference-reset rules — they are not differentiation event data.
