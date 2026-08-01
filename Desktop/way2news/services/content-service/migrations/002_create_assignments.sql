CREATE TABLE IF NOT EXISTS assignments (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  reporter_id UUID NOT NULL,
  created_by UUID NOT NULL,
  title VARCHAR(500) NOT NULL,
  brief TEXT NOT NULL DEFAULT '',
  location VARCHAR(255) NOT NULL DEFAULT '',
  priority VARCHAR(20) NOT NULL DEFAULT 'normal',
  status VARCHAR(20) NOT NULL DEFAULT 'new',
  due_at TIMESTAMPTZ,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_assignments_reporter_status
ON assignments(reporter_id, status, due_at DESC);

CREATE INDEX IF NOT EXISTS idx_assignments_status
ON assignments(status, created_at DESC);
