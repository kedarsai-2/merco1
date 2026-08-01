-- Align user_sessions columns with OtpRepository expectations
ALTER TABLE user_sessions ADD COLUMN IF NOT EXISTS device_name VARCHAR(120);
ALTER TABLE user_sessions ADD COLUMN IF NOT EXISTS expires_at TIMESTAMPTZ;

UPDATE user_sessions
SET expires_at = refresh_token_expires_at
WHERE expires_at IS NULL AND refresh_token_expires_at IS NOT NULL;
