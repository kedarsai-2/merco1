-- Phase 4: Idempotency key for push-notification deduplication.
-- Prevents the same article-published event from generating duplicate
-- notifications when the Kafka consumer retries or the article-published
-- HTTP event fires more than once.
ALTER TABLE notifications
  ADD COLUMN IF NOT EXISTS idempotency_key VARCHAR(255);

-- Partial unique index: NULL keys are allowed (manual/admin notifications
-- don't carry a dedup key) — only keyed rows are constrained.
CREATE UNIQUE INDEX IF NOT EXISTS idx_notifications_idempotency_key
  ON notifications(idempotency_key)
  WHERE idempotency_key IS NOT NULL;
