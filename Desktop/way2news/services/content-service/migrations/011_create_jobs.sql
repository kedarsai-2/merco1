-- Jobs & government-exam notifications. state_id references regions(id) to match
-- this schema's region-as-district model (there is no separate states table).

CREATE EXTENSION IF NOT EXISTS pgcrypto;

CREATE TABLE IF NOT EXISTS jobs (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  title VARCHAR(500) NOT NULL,
  organization VARCHAR(300) NOT NULL,
  description TEXT,
  category VARCHAR(100),
  state_id UUID REFERENCES regions(id) ON DELETE SET NULL,
  qualification VARCHAR(300),
  total_posts INTEGER,
  apply_start_date DATE,
  apply_end_date DATE NOT NULL,
  notification_date DATE,
  result_date DATE,
  official_url VARCHAR(1000) NOT NULL,
  source_name VARCHAR(200),
  is_active BOOLEAN NOT NULL DEFAULT TRUE,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_jobs_apply_end_date ON jobs(apply_end_date);
CREATE INDEX IF NOT EXISTS idx_jobs_state_id ON jobs(state_id);
CREATE INDEX IF NOT EXISTS idx_jobs_category ON jobs(category);
