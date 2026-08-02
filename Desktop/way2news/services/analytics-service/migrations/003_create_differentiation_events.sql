-- Phase 1 Differentiation: PII-free event stream for the three reader features.
-- event_data MUST NOT contain: full text, email, tokens, precise location, or
-- sensitive interest names. The service layer sanitizer enforces this.

CREATE TABLE IF NOT EXISTS differentiation_events (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  event_type VARCHAR(60) NOT NULL,
  -- trust_indicator_opened, supporting_source_opened, correction_history_opened,
  -- why_story_opened, why_story_preference_changed, local_impact_opened,
  -- local_impact_official_source_opened
  article_id UUID,
  session_id VARCHAR(255),
  user_id UUID, -- nullable, only for authenticated users
  event_data JSONB NOT NULL DEFAULT '{}',
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_diff_events_type_created ON differentiation_events(event_type, created_at DESC);
CREATE INDEX IF NOT EXISTS idx_diff_events_article ON differentiation_events(article_id) WHERE article_id IS NOT NULL;
