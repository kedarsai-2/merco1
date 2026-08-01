-- Phase 4: Complete publishing workflow
-- Adds scheduled publishing, editorial audit log, correction history,
-- editor assignment, and all missing state columns.

-- Extend status column to accommodate new states
ALTER TABLE articles ALTER COLUMN status TYPE VARCHAR(30);

-- New operational columns
ALTER TABLE articles
  ADD COLUMN IF NOT EXISTS scheduled_publish_at  TIMESTAMPTZ,
  ADD COLUMN IF NOT EXISTS assigned_editor_id    UUID,
  ADD COLUMN IF NOT EXISTS rejected_reason       TEXT,
  ADD COLUMN IF NOT EXISTS changes_requested_reason TEXT,
  ADD COLUMN IF NOT EXISTS correction_count      INTEGER NOT NULL DEFAULT 0;

-- Partial index: lets the scheduler scan only eligible rows
CREATE INDEX IF NOT EXISTS idx_articles_scheduled
  ON articles(scheduled_publish_at ASC)
  WHERE status = 'scheduled' AND scheduled_publish_at IS NOT NULL;

-- Editor workqueue index
CREATE INDEX IF NOT EXISTS idx_articles_editor
  ON articles(assigned_editor_id)
  WHERE assigned_editor_id IS NOT NULL;

-- Index for pending_review queue (editors poll this)
CREATE INDEX IF NOT EXISTS idx_articles_pending_review
  ON articles(created_at DESC)
  WHERE status = 'pending_review' AND deleted_at IS NULL;

-- Immutable editorial audit log
CREATE TABLE IF NOT EXISTS article_editorial_log (
  id           UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  article_id   UUID NOT NULL REFERENCES articles(id) ON DELETE CASCADE,
  actor_id     UUID NOT NULL,
  action       VARCHAR(50)  NOT NULL,
  from_status  VARCHAR(30),
  to_status    VARCHAR(30),
  reason       TEXT,
  metadata     JSONB NOT NULL DEFAULT '{}',
  created_at   TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_editorial_log_article
  ON article_editorial_log(article_id, created_at DESC);
CREATE INDEX IF NOT EXISTS idx_editorial_log_actor
  ON article_editorial_log(actor_id, created_at DESC);

-- Correction history (each published correction is a snapshot of the old content)
CREATE TABLE IF NOT EXISTS article_correction_history (
  id               UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  article_id       UUID NOT NULL REFERENCES articles(id) ON DELETE CASCADE,
  editor_id        UUID NOT NULL,
  summary          TEXT NOT NULL,
  correction_type  VARCHAR(20) NOT NULL DEFAULT 'factual',
  previous_title   VARCHAR(500),
  previous_excerpt TEXT,
  previous_content TEXT,
  corrected_at     TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_correction_history_article
  ON article_correction_history(article_id, corrected_at DESC);
