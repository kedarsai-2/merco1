-- Add RBAC roles array to existing users table (idempotent).
ALTER TABLE users
  ADD COLUMN IF NOT EXISTS roles TEXT[] NOT NULL DEFAULT '{user}';

UPDATE users
SET roles = '{user}'
WHERE roles IS NULL;
