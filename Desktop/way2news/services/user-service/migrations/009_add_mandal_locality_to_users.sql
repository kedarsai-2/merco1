-- Hyperlocal preference fields below district. Stored as UUID text ids that
-- reference content-service's mandals/localities tables (cross-service, no FK,
-- matching the existing region/district string convention). Nullable.
ALTER TABLE users
  ADD COLUMN IF NOT EXISTS mandal_id UUID,
  ADD COLUMN IF NOT EXISTS locality_id UUID;
