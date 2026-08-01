-- Reconcile the `notifications` table with the columns the application code
-- actually queries (NotificationsRepository.create/list/markAsSent/markAsFailed).
-- Migration 001 created the table with a different column set (type, body,
-- data, is_sent, expires_at) than the repository has always used (article_id,
-- message, channel, status, retry_count, last_error) — the repository's own
-- CREATE TABLE for these columns only ever lived in a dead, never-invoked
-- initSchema() fallback, so the live table was missing columns every real
-- query already depended on. Adding them here (idempotent) makes the table
-- match the code that has always run against it.
--
-- `is_read` already exists from migration 001 and is correct — this migration
-- adds `read_at` alongside it to support idempotent mark-read (the first call
-- sets it, repeat calls leave it unchanged via COALESCE).
ALTER TABLE notifications
  ADD COLUMN IF NOT EXISTS article_id UUID,
  ADD COLUMN IF NOT EXISTS message VARCHAR(500),
  ADD COLUMN IF NOT EXISTS channel VARCHAR(20),
  ADD COLUMN IF NOT EXISTS status VARCHAR(20) NOT NULL DEFAULT 'pending',
  ADD COLUMN IF NOT EXISTS retry_count INT NOT NULL DEFAULT 0,
  ADD COLUMN IF NOT EXISTS last_error TEXT,
  ADD COLUMN IF NOT EXISTS read_at TIMESTAMPTZ;

-- Backfill any pre-existing rows written under the old (type/body) shape so
-- `message` is never NULL for a row the API might still return.
UPDATE notifications
SET message = COALESCE(message, body, '')
WHERE message IS NULL;

CREATE TABLE IF NOT EXISTS notification_delivery_log (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    notification_id UUID NOT NULL REFERENCES notifications(id) ON DELETE CASCADE,
    attempt INT NOT NULL,
    status VARCHAR(20) NOT NULL,
    error TEXT,
    delivered_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);
