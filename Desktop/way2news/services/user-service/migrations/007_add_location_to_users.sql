-- Add onboarding location fields to users (idempotent).
-- district/state are free-text (matching the existing interests/preferred_languages
-- string-array convention) rather than FKs — there is no canonical districts/states
-- reference table in this database today (see content-service's district/category
-- controllers, which are hardcoded stubs, not real tables). Application-level
-- allow-list validation is applied in UpdateUserPreferencesDto instead.
ALTER TABLE users
  ADD COLUMN IF NOT EXISTS district VARCHAR(120),
  ADD COLUMN IF NOT EXISTS state VARCHAR(120);
