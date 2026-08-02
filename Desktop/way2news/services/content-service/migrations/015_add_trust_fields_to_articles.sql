-- Phase 1 Differentiation: Trust Card backend.
-- Verification is editorial-only and never inferred from data (e.g. a URL never
-- implies VERIFIED). Every state change is audited. All columns default to the
-- safe UNVERIFIED / false state so existing rows are unaffected.

ALTER TABLE articles
  ADD COLUMN IF NOT EXISTS verification_state VARCHAR(30) NOT NULL DEFAULT 'UNVERIFIED',
  -- VERIFIED_SOURCE, OFFICIAL_SOURCE, PARTNER_SOURCE, COMMUNITY_REPORT, DEVELOPING, DISPUTED, UNVERIFIED
  ADD COLUMN IF NOT EXISTS is_developing BOOLEAN NOT NULL DEFAULT false,
  ADD COLUMN IF NOT EXISTS is_sponsored BOOLEAN NOT NULL DEFAULT false,
  ADD COLUMN IF NOT EXISTS sponsor_disclosure TEXT,
  ADD COLUMN IF NOT EXISTS verification_changed_by UUID,
  ADD COLUMN IF NOT EXISTS verification_changed_at TIMESTAMPTZ;

CREATE INDEX IF NOT EXISTS idx_articles_verification_state ON articles(verification_state);

-- Source links: supporting evidence / primary sources for a story.
CREATE TABLE IF NOT EXISTS article_source_links (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  article_id UUID NOT NULL REFERENCES articles(id) ON DELETE CASCADE,
  url VARCHAR(2000) NOT NULL,
  label VARCHAR(300),
  is_primary BOOLEAN NOT NULL DEFAULT false,
  sort_order INTEGER NOT NULL DEFAULT 0,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  CONSTRAINT chk_source_url_scheme CHECK (url ~* '^https?://')
);

CREATE INDEX IF NOT EXISTS idx_source_links_article ON article_source_links(article_id, sort_order);

-- Verification audit log: immutable, append-only history of state changes.
CREATE TABLE IF NOT EXISTS article_verification_audit (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  article_id UUID NOT NULL REFERENCES articles(id) ON DELETE CASCADE,
  changed_by UUID NOT NULL,
  from_state VARCHAR(30),
  to_state VARCHAR(30) NOT NULL,
  reason TEXT,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_verification_audit_article ON article_verification_audit(article_id, created_at DESC);
