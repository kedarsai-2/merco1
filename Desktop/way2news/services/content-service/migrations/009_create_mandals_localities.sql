-- Hyperlocal administrative depth below district.
-- In this schema a "district" is a `regions` row (articles.region_id -> regions.id),
-- and state is the text column regions.state_province. Mandals/localities therefore
-- reference regions(id) as their district anchor rather than nonexistent
-- districts/states tables.

CREATE EXTENSION IF NOT EXISTS pgcrypto;

CREATE TABLE IF NOT EXISTS mandals (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  name VARCHAR(100) NOT NULL,
  name_te VARCHAR(100),
  name_hi VARCHAR(100),
  district_id UUID NOT NULL REFERENCES regions(id) ON DELETE CASCADE,
  state_province VARCHAR(100),
  is_active BOOLEAN NOT NULL DEFAULT TRUE,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_mandals_district_id ON mandals(district_id);
CREATE INDEX IF NOT EXISTS idx_mandals_active ON mandals(is_active) WHERE is_active = TRUE;

CREATE TABLE IF NOT EXISTS localities (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  name VARCHAR(150) NOT NULL,
  name_te VARCHAR(150),
  name_hi VARCHAR(150),
  mandal_id UUID NOT NULL REFERENCES mandals(id) ON DELETE CASCADE,
  district_id UUID NOT NULL REFERENCES regions(id) ON DELETE CASCADE,
  is_active BOOLEAN NOT NULL DEFAULT TRUE,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_localities_mandal_id ON localities(mandal_id);
CREATE INDEX IF NOT EXISTS idx_localities_district_id ON localities(district_id);
CREATE INDEX IF NOT EXISTS idx_localities_active ON localities(is_active) WHERE is_active = TRUE;
