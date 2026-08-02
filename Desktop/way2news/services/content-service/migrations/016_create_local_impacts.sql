-- Phase 1 Differentiation: Local Impact backend.
-- Editorially-authored, verified structured facts about how a story affects a
-- reader locally (service interruptions, deadlines, closures, etc.). Never
-- AI-inferred. Carries explicit expiry so stale urgency self-heals.

DO $$ BEGIN
  CREATE TYPE impact_type AS ENUM (
    'SERVICE_INTERRUPTION',
    'ROAD_CLOSURE',
    'WEATHER_ALERT',
    'DEADLINE',
    'EXAM_SCHEDULE',
    'SCHOOL_UPDATE',
    'TRANSPORT_CHANGE',
    'GOVERNMENT_SERVICE',
    'PUBLIC_SAFETY',
    'EVENT',
    'OTHER'
  );
EXCEPTION WHEN duplicate_object THEN NULL; END $$;

DO $$ BEGIN
  CREATE TYPE impact_status AS ENUM (
    'ANNOUNCED',
    'CONFIRMED',
    'CHANGED',
    'CANCELLED',
    'EXPIRED'
  );
EXCEPTION WHEN duplicate_object THEN NULL; END $$;

CREATE TABLE IF NOT EXISTS local_impacts (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  article_id UUID NOT NULL REFERENCES articles(id) ON DELETE CASCADE,
  impact_type impact_type NOT NULL,
  status impact_status NOT NULL DEFAULT 'ANNOUNCED',
  title VARCHAR(500) NOT NULL,
  who_is_affected TEXT,
  effective_at TIMESTAMPTZ,
  deadline_at TIMESTAMPTZ,
  expires_at TIMESTAMPTZ, -- when to stop showing as urgent/active
  official_url VARCHAR(2000),
  official_phone VARCHAR(30),
  official_contact_name VARCHAR(200),
  verified_at TIMESTAMPTZ NOT NULL DEFAULT NOW(), -- last editorial verification time
  created_by UUID NOT NULL,
  updated_by UUID,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  CONSTRAINT chk_official_url_scheme CHECK (official_url IS NULL OR official_url ~* '^https?://')
);

CREATE INDEX IF NOT EXISTS idx_local_impacts_article ON local_impacts(article_id);
CREATE INDEX IF NOT EXISTS idx_local_impacts_deadline ON local_impacts(deadline_at) WHERE deadline_at IS NOT NULL;

-- Affected locations: references the hyperlocal taxonomy; location_label is
-- denormalized so impacts render offline without a taxonomy join.
CREATE TABLE IF NOT EXISTS local_impact_locations (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  impact_id UUID NOT NULL REFERENCES local_impacts(id) ON DELETE CASCADE,
  state_id UUID,
  district_id UUID,
  mandal_id UUID,
  locality_id UUID,
  location_label VARCHAR(200), -- display name (denormalized for offline resilience)
  sort_order INTEGER NOT NULL DEFAULT 0
);

CREATE INDEX IF NOT EXISTS idx_impact_locations_impact ON local_impact_locations(impact_id);
