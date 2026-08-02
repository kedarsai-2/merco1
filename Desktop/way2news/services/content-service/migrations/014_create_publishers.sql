-- Phase 1 Differentiation: real publishers table backing the pre-existing
-- articles.publisher_id column (which had no table until now).
-- Additive and non-destructive: no FK is added to articles.publisher_id so
-- historical rows with orphan/placeholder publisher ids are not invalidated.

CREATE TABLE IF NOT EXISTS publishers (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  name VARCHAR(300) NOT NULL,
  logo_url VARCHAR(1000),
  source_type VARCHAR(30) NOT NULL DEFAULT 'UNVERIFIED',
  -- source_type values: VERIFIED_SOURCE, OFFICIAL_SOURCE, PARTNER_SOURCE,
  --   COMMUNITY_REPORT, DEVELOPING, DISPUTED, UNVERIFIED
  website_url VARCHAR(1000),
  description TEXT,
  is_active BOOLEAN NOT NULL DEFAULT true,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_publishers_is_active ON publishers(is_active);
