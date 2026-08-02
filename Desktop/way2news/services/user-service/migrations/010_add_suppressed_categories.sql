-- Phase 1 Differentiation: "Show fewer like this" from the Why This Story sheet.
-- Append-only list (capped at 20 entries app-side) of category slugs the reader
-- has asked to see less of. Passed to feed-service as a filter at read time.

ALTER TABLE users ADD COLUMN IF NOT EXISTS suppressed_category_slugs JSONB NOT NULL DEFAULT '[]';
