-- Feed service schema
CREATE EXTENSION IF NOT EXISTS pgcrypto;

-- Create user_feeds table
CREATE TABLE IF NOT EXISTS user_feeds (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID NOT NULL,
    article_id UUID NOT NULL,
    score DECIMAL(5,4) DEFAULT 0,
    source VARCHAR(20) DEFAULT 'editorial',
    is_read BOOLEAN DEFAULT FALSE,
    is_bookmarked BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    UNIQUE(user_id, article_id)
);

-- Create feed_preferences table
CREATE TABLE IF NOT EXISTS feed_preferences (
    user_id UUID PRIMARY KEY,
    preferred_sources TEXT[] DEFAULT '{}',
    preferred_categories TEXT[] DEFAULT '{}',
    preferred_regions TEXT[] DEFAULT '{}',
    blackout_hours JSONB DEFAULT '{"start":"","end":""}',
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- Create schema_migrations
CREATE TABLE IF NOT EXISTS schema_migrations (
    version VARCHAR(50) PRIMARY KEY,
    name VARCHAR(255) NOT NULL,
    executed_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    checksum VARCHAR(64) NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_user_feeds_user ON user_feeds(user_id, created_at DESC);
CREATE INDEX IF NOT EXISTS idx_user_feeds_article ON user_feeds(article_id);

INSERT INTO schema_migrations (version, name, checksum)
VALUES ('001', 'create-feed-schema', 'b3c4d5e6f7a8b9c0d1e2f3a4b5c6d7e8f9a0b1c2d3e4f5a6b7c8d9e0f1a2b3c4')
ON CONFLICT (version) DO NOTHING;