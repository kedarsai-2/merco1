-- ===== user-service =====
-- /Users/saichaitanya/Desktop/way2news/services/user-service/migrations/001_create_users_schema.sql
-- Create users table
CREATE EXTENSION IF NOT EXISTS pgcrypto;

CREATE TABLE IF NOT EXISTS users (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    email VARCHAR(255) UNIQUE NOT NULL,
    name VARCHAR(255) NOT NULL,
    interests TEXT[] DEFAULT '{}',
    preferred_languages TEXT[] DEFAULT '{}',
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    last_login_at TIMESTAMPTZ
);

-- Create sessions table
CREATE TABLE IF NOT EXISTS user_sessions (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    device_id VARCHAR(255),
    refresh_token_hash VARCHAR(255) NOT NULL,
    refresh_token_expires_at TIMESTAMPTZ NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- Create OTPs table
CREATE TABLE IF NOT EXISTS otps (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    email VARCHAR(255) NOT NULL,
    hashed_otp VARCHAR(255) NOT NULL,
    expires_at TIMESTAMPTZ NOT NULL,
    attempts INT NOT NULL DEFAULT 0,
    max_attempts INT NOT NULL DEFAULT 5,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- Create article_reads table
CREATE TABLE IF NOT EXISTS article_reads (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    article_id UUID NOT NULL,
    read_duration_seconds INT NOT NULL,
    read_percent INTEGER,
    device_type VARCHAR(20),
    referrer TEXT,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- Create indexes
CREATE INDEX IF NOT EXISTS idx_users_email ON users(email);
CREATE INDEX IF NOT EXISTS idx_users_created_at ON users(created_at DESC);
CREATE INDEX IF NOT EXISTS idx_user_sessions_user_id ON user_sessions(user_id, created_at DESC);
CREATE INDEX IF NOT EXISTS idx_otps_email_expires ON otps(email, expires_at DESC);
CREATE INDEX IF NOT EXISTS idx_article_reads_user_id ON article_reads(user_id, created_at DESC);

-- Create version tracking table
CREATE TABLE IF NOT EXISTS schema_migrations (
    version VARCHAR(50) PRIMARY KEY,
    name VARCHAR(255) NOT NULL,
    executed_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    checksum VARCHAR(64) NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- Insert this migration record
INSERT INTO schema_migrations (version, name, checksum)
VALUES ('001', 'create-users-schema', '2c26b46b68ffc68ff99b453c1d30413413422d706483bfa0f98a5e886266e7ae')
ON CONFLICT (version) DO NOTHING;
-- /Users/saichaitanya/Desktop/way2news/services/user-service/migrations/002_align_user_sessions_schema.sql
-- Align user_sessions columns with OtpRepository expectations
ALTER TABLE user_sessions ADD COLUMN IF NOT EXISTS device_name VARCHAR(120);
ALTER TABLE user_sessions ADD COLUMN IF NOT EXISTS expires_at TIMESTAMPTZ;

UPDATE user_sessions
SET expires_at = refresh_token_expires_at
WHERE expires_at IS NULL AND refresh_token_expires_at IS NOT NULL;

-- /Users/saichaitanya/Desktop/way2news/services/user-service/migrations/003_create_user_bookmarks.sql
CREATE TABLE IF NOT EXISTS user_bookmarks (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  article_id UUID NOT NULL,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  UNIQUE (user_id, article_id)
);

CREATE INDEX IF NOT EXISTS idx_user_bookmarks_user_id
ON user_bookmarks(user_id, created_at DESC);

-- /Users/saichaitanya/Desktop/way2news/services/user-service/migrations/004_create_user_push_tokens.sql
CREATE TABLE IF NOT EXISTS user_push_tokens (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL,
  token TEXT NOT NULL,
  platform VARCHAR(20) NOT NULL DEFAULT 'unknown',
  is_active BOOLEAN NOT NULL DEFAULT TRUE,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  UNIQUE(user_id, token)
);

CREATE INDEX IF NOT EXISTS idx_user_push_tokens_user
ON user_push_tokens(user_id, updated_at DESC);

-- /Users/saichaitanya/Desktop/way2news/services/user-service/migrations/005_add_user_roles.sql
-- Add RBAC roles array to existing users table (idempotent).
ALTER TABLE users
  ADD COLUMN IF NOT EXISTS roles TEXT[] NOT NULL DEFAULT '{user}';

UPDATE users
SET roles = '{user}'
WHERE roles IS NULL;

-- /Users/saichaitanya/Desktop/way2news/services/user-service/migrations/006_add_bookmark_unique_constraint.sql
-- Add a hard uniqueness constraint on user_bookmarks (user_id, article_id).
-- This guarantees that toggle operations are idempotent — preventing the
-- "duplicate bookmark" race that the repository currently relies on
-- application-level checks to defend against.

DO $$
BEGIN
  IF NOT EXISTS (
    SELECT 1 FROM pg_constraint WHERE conname = 'user_bookmarks_user_article_unique'
  ) THEN
    ALTER TABLE user_bookmarks
      ADD CONSTRAINT user_bookmarks_user_article_unique
      UNIQUE (user_id, article_id);
  END IF;
END $$;

-- Index on article_id for "who bookmarked this article" queries.
CREATE INDEX IF NOT EXISTS idx_user_bookmarks_article
ON user_bookmarks(article_id, created_at DESC);
-- ===== content-service =====
-- /Users/saichaitanya/Desktop/way2news/services/content-service/migrations/001_create_articles_schema.sql
-- Create articles table
CREATE EXTENSION IF NOT EXISTS pgcrypto;
CREATE EXTENSION IF NOT EXISTS postgis;

CREATE TABLE IF NOT EXISTS articles (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    title VARCHAR(500) NOT NULL,
    slug VARCHAR(500) NOT NULL,
    excerpt TEXT,
    content TEXT NOT NULL,
    author_id UUID NOT NULL,
    publisher_id UUID NOT NULL,
    region_id UUID NOT NULL,
    category_id UUID NOT NULL,
    status VARCHAR(20) NOT NULL DEFAULT 'draft',
    priority INTEGER DEFAULT 0,
    featured BOOLEAN DEFAULT FALSE,
    breaking BOOLEAN DEFAULT FALSE,
    published_at TIMESTAMPTZ,
    views_count INTEGER DEFAULT 0,
    likes_count INTEGER DEFAULT 0,
    comments_count INTEGER DEFAULT 0,
    deleted_at TIMESTAMPTZ,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- Create categories table
CREATE TABLE IF NOT EXISTS categories (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    name VARCHAR(100) NOT NULL,
    slug VARCHAR(100) UNIQUE NOT NULL,
    description TEXT,
    icon_url TEXT,
    parent_id UUID REFERENCES categories(id),
    sort_order INTEGER DEFAULT 0,
    active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- Create regions table
CREATE TABLE IF NOT EXISTS regions (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    name VARCHAR(100) NOT NULL,
    country_code CHAR(2) NOT NULL,
    state_province VARCHAR(100),
    city VARCHAR(100),
    centroid GEOGRAPHY(POINT, 4326),
    boundary GEOGRAPHY(MULTIPOLYGON, 4326),
    timezone VARCHAR(50) NOT NULL,
    language_code CHAR(2) DEFAULT 'en',
    active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- Create media_assets table
CREATE TABLE IF NOT EXISTS media_assets (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    article_id UUID REFERENCES articles(id),
    type VARCHAR(20) NOT NULL,
    url TEXT NOT NULL,
    thumbnail_url TEXT,
    alt_text TEXT,
    caption TEXT,
    width INTEGER,
    height INTEGER,
    file_size INTEGER,
    mime_type VARCHAR(100),
    uploaded_by UUID REFERENCES users(id),
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- Create comments table
CREATE TABLE IF NOT EXISTS comments (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    article_id UUID NOT NULL REFERENCES articles(id),
    user_id UUID NOT NULL REFERENCES users(id),
    parent_id UUID REFERENCES comments(id),
    content TEXT NOT NULL,
    status VARCHAR(20) DEFAULT 'pending',
    likes_count INTEGER DEFAULT 0,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- Create article_saves table (bookmarks)
CREATE TABLE IF NOT EXISTS article_saves (
    user_id UUID REFERENCES users(id) ON DELETE CASCADE,
    article_id UUID REFERENCES articles(id) ON DELETE CASCADE,
    folder VARCHAR(50) DEFAULT 'default',
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    PRIMARY KEY (user_id, article_id)
);

-- Create indexes
CREATE INDEX IF NOT EXISTS idx_articles_published_at ON articles(published_at DESC NULLS LAST);
CREATE INDEX IF NOT EXISTS idx_articles_region_category ON articles(region_id, category_id, published_at);
CREATE INDEX IF NOT EXISTS idx_articles_status ON articles(status, published_at);
CREATE INDEX IF NOT EXISTS idx_articles_slug ON articles(slug);
CREATE INDEX IF NOT EXISTS idx_articles_breaking ON articles(breaking) WHERE breaking = TRUE;
CREATE UNIQUE INDEX idx_articles_slug_deleted ON articles(slug) WHERE deleted_at IS NULL;
CREATE INDEX idx_articles_fts ON articles USING GIN(
    to_tsvector('english', title || ' ' || COALESCE(excerpt, '') || ' ' || COALESCE(content, ''))
);
-- /Users/saichaitanya/Desktop/way2news/services/content-service/migrations/001_create_comments.sql
CREATE TABLE IF NOT EXISTS comments (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  article_id UUID NOT NULL,
  author_id UUID NOT NULL,
  author_name VARCHAR(255) NOT NULL,
  body TEXT NOT NULL,
  moderated BOOLEAN NOT NULL DEFAULT FALSE,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_comments_article_id
ON comments(article_id, created_at DESC);

-- /Users/saichaitanya/Desktop/way2news/services/content-service/migrations/002_add_comment_user_index.sql
-- Migration: add missing index for comments.user_id lookup and a covering
-- index for thread queries. Both columns are FKs that get hit on moderation
-- dashboards and per-user comment listings.

CREATE INDEX IF NOT EXISTS idx_comments_user_id
ON comments(user_id, created_at DESC);

-- Composite index supporting the common moderation query path:
-- WHERE article_id = $1 AND status = 'pending' ORDER BY created_at DESC
CREATE INDEX IF NOT EXISTS idx_comments_article_status_created
ON comments(article_id, status, created_at DESC);

-- index on likes_count for "trending comments" queries
CREATE INDEX IF NOT EXISTS idx_comments_likes_count
ON comments(likes_count DESC) WHERE status = 'approved';
-- /Users/saichaitanya/Desktop/way2news/services/content-service/migrations/002_create_assignments.sql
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

-- /Users/saichaitanya/Desktop/way2news/services/content-service/migrations/003_extend_media_assets.sql
ALTER TABLE media_assets
  ADD COLUMN IF NOT EXISTS status VARCHAR(20) NOT NULL DEFAULT 'pending',
  ADD COLUMN IF NOT EXISTS mime_type VARCHAR(100),
  ADD COLUMN IF NOT EXISTS file_name VARCHAR(500),
  ADD COLUMN IF NOT EXISTS storage_key TEXT;

CREATE INDEX IF NOT EXISTS idx_media_assets_uploaded_by
ON media_assets(uploaded_by, created_at DESC);

-- /Users/saichaitanya/Desktop/way2news/services/content-service/migrations/004_add_media_indexes.sql
-- Add covering indexes that the content-service media module uses.
-- The main lookup paths are: status='ready' for serving, article_id for
-- embedding in stories, and type='image' for image-only endpoints.

CREATE INDEX IF NOT EXISTS idx_media_assets_status_created
ON media_assets(status, created_at DESC);

CREATE INDEX IF NOT EXISTS idx_media_assets_article_id
ON media_assets(article_id);

CREATE INDEX IF NOT EXISTS idx_media_assets_type
ON media_assets(type) WHERE status = 'ready';
-- ===== feed-service =====
-- /Users/saichaitanya/Desktop/way2news/services/feed-service/migrations/001_create_feed_schema.sql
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
-- /Users/saichaitanya/Desktop/way2news/services/feed-service/migrations/002_create_feed_reads.sql
-- Feed read tracking (used by POST /v1/feed/read)
CREATE TABLE IF NOT EXISTS feed_reads (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL,
  article_id UUID NOT NULL,
  read_duration_seconds INTEGER NOT NULL,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_feed_reads_user_created
ON feed_reads(user_id, created_at DESC);

-- ===== notification-service =====
-- /Users/saichaitanya/Desktop/way2news/services/notification-service/migrations/001_create_notifications_schema.sql
-- Notification service schema
CREATE EXTENSION IF NOT EXISTS pgcrypto;

CREATE TABLE IF NOT EXISTS notifications (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID NOT NULL,
    type VARCHAR(50) NOT NULL,
    title VARCHAR(255) NOT NULL,
    body TEXT,
    data JSONB DEFAULT '{}',
    is_read BOOLEAN DEFAULT FALSE,
    is_sent BOOLEAN DEFAULT FALSE,
    sent_at TIMESTAMPTZ,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    expires_at TIMESTAMPTZ
);

CREATE TABLE IF NOT EXISTS notification_preferences (
    user_id UUID PRIMARY KEY,
    push_enabled BOOLEAN DEFAULT TRUE,
    email_enabled BOOLEAN DEFAULT TRUE,
    sms_enabled BOOLEAN DEFAULT FALSE,
    quiet_hours_start TIME,
    quiet_hours_end TIME,
    categories JSONB DEFAULT '[]',
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS schema_migrations (
    version VARCHAR(50) PRIMARY KEY,
    name VARCHAR(255) NOT NULL,
    executed_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    checksum VARCHAR(64) NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_notifications_user ON notifications(user_id, created_at DESC);
CREATE INDEX IF NOT EXISTS idx_notifications_user_unread ON notifications(user_id, is_read) WHERE is_read = FALSE;

INSERT INTO schema_migrations (version, name, checksum)
VALUES ('001', 'create-notifications-schema', 'c4d5e6f7a8b9c0d1e2f3a4b5c6d7e8f9a0b1c2d3e4f5a6b7c8d9e0f1a2b3c4d5')
ON CONFLICT (version) DO NOTHING;
-- ===== analytics-service =====
-- /Users/saichaitanya/Desktop/way2news/services/analytics-service/migrations/001_create_analytics_schema.sql
-- Analytics service schema
CREATE EXTENSION IF NOT EXISTS pgcrypto;

CREATE TABLE IF NOT EXISTS page_views (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID,
    session_id VARCHAR(255),
    article_id UUID NOT NULL,
    device_type VARCHAR(20),
    referrer TEXT,
    scroll_depth INTEGER,
    read_time_seconds INTEGER,
    bounce BOOLEAN DEFAULT FALSE,
    country_code CHAR(2),
    region VARCHAR(100),
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS article_metrics (
    article_id UUID PRIMARY KEY,
    views_count INTEGER DEFAULT 0,
    unique_views INTEGER DEFAULT 0,
    avg_read_time_seconds INTEGER DEFAULT 0,
    avg_scroll_depth INTEGER DEFAULT 0,
    shares_count INTEGER DEFAULT 0,
    engagement_score DECIMAL(5,2) DEFAULT 0,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS daily_metrics (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    date DATE NOT NULL,
    metric_type VARCHAR(50) NOT NULL,
    metric_value INTEGER DEFAULT 0,
    dimension JSONB DEFAULT '{}',
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    UNIQUE(date, metric_type, dimension)
);

CREATE TABLE IF NOT EXISTS schema_migrations (
    version VARCHAR(50) PRIMARY KEY,
    name VARCHAR(255) NOT NULL,
    executed_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    checksum VARCHAR(64) NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_page_views_article ON page_views(article_id, created_at DESC);
CREATE INDEX IF NOT EXISTS idx_page_views_user ON page_views(user_id, created_at DESC) WHERE user_id IS NOT NULL;
CREATE INDEX IF NOT EXISTS idx_daily_metrics_date ON daily_metrics(date DESC);

INSERT INTO schema_migrations (version, name, checksum)
VALUES ('001', 'create-analytics-schema', 'd5e6f7a8b9c0d1e2f3a4b5c6d7e8f9a0b1c2d3e4f5a6b7c8d9e0f1a2b3c4d5e6')
ON CONFLICT (version) DO NOTHING;
-- /Users/saichaitanya/Desktop/way2news/services/analytics-service/migrations/002_create_event_ingestion_tables.sql
-- Event ingestion tables for analytics streaming pipeline
CREATE TABLE IF NOT EXISTS analytics_events (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    event_type VARCHAR(100) NOT NULL,
    user_id UUID,
    article_id UUID,
    payload JSONB NOT NULL DEFAULT '{}'::jsonb,
    occurred_at TIMESTAMPTZ NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS consumed_kafka_events (
    event_id VARCHAR(255) PRIMARY KEY,
    topic VARCHAR(255) NOT NULL,
    "partition" INTEGER NOT NULL,
    "offset" VARCHAR(64) NOT NULL,
    consumed_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_analytics_events_type_occurred
ON analytics_events(event_type, occurred_at DESC);

CREATE INDEX IF NOT EXISTS idx_consumed_kafka_events_topic_partition_offset
ON consumed_kafka_events(topic, "partition", "offset");

-- ===== monetization-service =====
-- /Users/saichaitanya/Desktop/way2news/services/monetization-service/migrations/001_create_monetization_schema.sql
-- Monetization service schema
CREATE EXTENSION IF NOT EXISTS pgcrypto;

CREATE TABLE IF NOT EXISTS subscription_plans (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    name VARCHAR(100) NOT NULL,
    slug VARCHAR(100) UNIQUE NOT NULL,
    price_monthly INTEGER,
    price_annual INTEGER,
    features JSONB NOT NULL DEFAULT '{}',
    stripe_price_id_monthly VARCHAR(255),
    stripe_price_id_annual VARCHAR(255),
    active BOOLEAN DEFAULT TRUE,
    sort_order INTEGER DEFAULT 0,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS subscriptions (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID NOT NULL,
    plan_id UUID NOT NULL,
    stripe_subscription_id VARCHAR(255) UNIQUE,
    stripe_customer_id VARCHAR(255),
    status VARCHAR(20) NOT NULL,
    current_period_start TIMESTAMPTZ,
    current_period_end TIMESTAMPTZ,
    trial_ends_at TIMESTAMPTZ,
    canceled_at TIMESTAMPTZ,
    cancel_at_period_end BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS payments (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID NOT NULL,
    subscription_id UUID,
    amount INTEGER NOT NULL,
    currency CHAR(3) DEFAULT 'USD',
    stripe_payment_intent_id VARCHAR(255),
    status VARCHAR(20) NOT NULL,
    payment_method VARCHAR(50),
    description TEXT,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS revenue_shares (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    publisher_id UUID NOT NULL,
    article_id UUID NOT NULL,
    period_start DATE NOT NULL,
    period_end DATE NOT NULL,
    revenue_type VARCHAR(20) NOT NULL,
    gross_revenue INTEGER NOT NULL,
    platform_fee_rate DECIMAL(5,2) DEFAULT 30.00,
    platform_fee INTEGER NOT NULL,
    publisher_share INTEGER NOT NULL,
    status VARCHAR(20) DEFAULT 'pending',
    paid_at TIMESTAMPTZ,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS schema_migrations (
    version VARCHAR(50) PRIMARY KEY,
    name VARCHAR(255) NOT NULL,
    executed_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    checksum VARCHAR(64) NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_subscriptions_user ON subscriptions(user_id);
CREATE INDEX IF NOT EXISTS idx_subscriptions_status ON subscriptions(status);
CREATE INDEX IF NOT EXISTS idx_payments_user ON payments(user_id, created_at DESC);
CREATE INDEX IF NOT EXISTS idx_revenue_shares_publisher ON revenue_shares(publisher_id, period_start DESC);

INSERT INTO schema_migrations (version, name, checksum)
VALUES ('001', 'create-monetization-schema', 'e6f7a8b9c0d1e2f3a4b5c6d7e8f9a0b1c2d3e4f5a6b7c8d9e0f1a2b3c4d5e6f7')
ON CONFLICT (version) DO NOTHING;
