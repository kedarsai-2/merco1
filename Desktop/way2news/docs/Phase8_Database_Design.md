# Phase 8 — Database Design
## Way2News Platform — PostgreSQL Schema

---

## 1. Schema Organisation

```
way2news
├── auth
│   ├── users
│   ├── user_sessions
│   ├── otps
│   ├── refresh_tokens
│   ├── reporters
│   └── editors
├── content
│   ├── articles
│   ├── article_media
│   ├── article_tags
│   ├── article_versions
│   └── categories
├── location
│   ├── states
│   ├── districts
│   └── languages
├── engagement
│   ├── comments
│   ├── comment_replies
│   ├── bookmarks
│   ├── article_likes
│   └── article_views
├── notifications
│   ├── notifications
│   ├── notification_topics
│   ├── notification_deliveries
│   └── notification_reads
├── system
│   ├── audit_logs
│   ├── advertisements
│   └── settings
└── media
    └── media (legacy — use article_media)
```

---

## 2. Core Tables

### 2.1 users

```sql
CREATE TABLE users (
    id                UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    phone_number      VARCHAR(15) UNIQUE NOT NULL,
    country_code      VARCHAR(5) DEFAULT '+91',
    language          VARCHAR(10) NOT NULL DEFAULT 'en',
    district_id       UUID NOT NULL REFERENCES districts(id),
    device_token      VARCHAR(255),
    is_active         BOOLEAN NOT NULL DEFAULT true,
    created_at        TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at        TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    last_login_at     TIMESTAMPTZ,
    deleted_at        TIMESTAMPTZ
);

CREATE UNIQUE INDEX idx_users_phone ON users(phone_number) WHERE deleted_at IS NULL;
CREATE INDEX idx_users_district ON users(district_id) WHERE is_active = true;
CREATE INDEX idx_users_language ON users(language) WHERE is_active = true;
```

### 2.2 user_sessions

```sql
CREATE TABLE user_sessions (
    id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id         UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    device_token    VARCHAR(255) NOT NULL,
    device_info     JSONB,
    ip_address      INET,
    last_active_at  TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    created_at      TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    expires_at      TIMESTAMPTZ NOT NULL
);

CREATE INDEX idx_sessions_user ON user_sessions(user_id);
CREATE INDEX idx_sessions_token ON user_sessions(device_token);
CREATE INDEX idx_sessions_expires ON user_sessions(expires_at);
```

### 2.3 otps

```sql
CREATE TABLE otps (
    id            UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    phone_number  VARCHAR(15) NOT NULL,
    code_hash     VARCHAR(255) NOT NULL,  -- bcrypt hash, never store plain OTP
    purpose       VARCHAR(20) NOT NULL DEFAULT 'login', -- login | register | reset
    attempts      INTEGER NOT NULL DEFAULT 0,
    max_attempts   INTEGER NOT NULL DEFAULT 3,
    expires_at    TIMESTAMPTZ NOT NULL,
    created_at    TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    used_at       TIMESTAMPTZ
);

CREATE INDEX idx_otps_phone ON otps(phone_number, purpose);
CREATE INDEX idx_otps_expires ON otps(expires_at) WHERE used_at IS NULL;

-- Auto-cleanup expired OTPs
CREATE OR REPLACE FUNCTION cleanup_expired_otps()
RETURNS void LANGUAGE sql AS $$
  DELETE FROM otps WHERE expires_at < NOW() AND used_at IS NULL;
$$;
```

### 2.4 reporters

```sql
CREATE TABLE reporters (
    id                UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id           UUID UNIQUE REFERENCES users(id) ON DELETE SET NULL,
    employee_id       VARCHAR(50) UNIQUE NOT NULL,
    email             VARCHAR(255) UNIQUE,
    name              VARCHAR(100) NOT NULL,
    avatar_url        VARCHAR(500),
    bio               TEXT,
    district_id       UUID NOT NULL REFERENCES districts(id),
    specialty         TEXT[] DEFAULT '{}',
    total_articles    INTEGER NOT NULL DEFAULT 0,
    approved_articles INTEGER NOT NULL DEFAULT 0,
    rejected_articles INTEGER NOT NULL DEFAULT 0,
    approval_rate     DECIMAL(5,2) GENERATED ALWAYS AS (
        CASE WHEN total_articles > 0
        THEN ROUND(approved_articles::NUMERIC / total_articles * 100, 2)
        ELSE 0 END
    ) STORED,
    is_active         BOOLEAN NOT NULL DEFAULT true,
    is_verified       BOOLEAN NOT NULL DEFAULT false,
    created_at        TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at        TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE UNIQUE INDEX idx_reporters_employee ON reporters(employee_id);
CREATE INDEX idx_reporters_district ON reporters(district_id);
CREATE INDEX idx_reporters_active ON reporters(is_active) WHERE is_active = true;
```

### 2.5 editors

```sql
CREATE TABLE editors (
    id          UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id     UUID UNIQUE REFERENCES users(id) ON DELETE SET NULL,
    email       VARCHAR(255) UNIQUE NOT NULL,
    name        VARCHAR(100) NOT NULL,
    avatar_url  VARCHAR(500),
    role        VARCHAR(30) NOT NULL DEFAULT 'editor', -- editor | senior_editor | desk_head
    district_id UUID REFERENCES districts(id),
    can_approve BOOLEAN NOT NULL DEFAULT true,
    can_reject  BOOLEAN NOT NULL DEFAULT true,
    can_schedule BOOLEAN NOT NULL DEFAULT true,
    can_manage_reporters BOOLEAN NOT NULL DEFAULT false,
    is_active   BOOLEAN NOT NULL DEFAULT true,
    created_at  TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at  TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE UNIQUE INDEX idx_editors_email ON editors(email);
CREATE INDEX idx_editors_district ON editors(district_id);
```

---

## 3. Content Tables

### 3.1 categories

```sql
CREATE TABLE categories (
    id          UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    name        VARCHAR(50) NOT NULL,
    slug        VARCHAR(50) UNIQUE NOT NULL,
    description TEXT,
    icon        VARCHAR(20),
    color       VARCHAR(7),
    parent_id   UUID REFERENCES categories(id),
    sort_order  INTEGER NOT NULL DEFAULT 0,
    is_active   BOOLEAN NOT NULL DEFAULT true,
    created_at  TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE UNIQUE INDEX idx_categories_slug ON categories(slug);
CREATE INDEX idx_categories_parent ON categories(parent_id);
CREATE INDEX idx_categories_active ON categories(is_active) WHERE is_active = true;
```

### 3.2 districts

```sql
CREATE TABLE districts (
    id          UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    state_id    UUID NOT NULL REFERENCES states(id),
    name        VARCHAR(100) NOT NULL,
    code        VARCHAR(10) UNIQUE NOT NULL,
    center_point GEOGRAPHY(Point, 4326),
    population  INTEGER,
    area_km2    INTEGER,
    sort_order  INTEGER NOT NULL DEFAULT 0,
    is_active   BOOLEAN NOT NULL DEFAULT true,
    created_at  TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE UNIQUE INDEX idx_districts_code ON districts(code);
CREATE INDEX idx_districts_state ON districts(state_id);
CREATE INDEX idx_districts_geo ON districts USING GIST(center_point);
```

### 3.3 states

```sql
CREATE TABLE states (
    id          UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    name        VARCHAR(100) NOT NULL,
    code        VARCHAR(10) UNIQUE NOT NULL,
    center_point GEOGRAPHY(Point, 4326),
    is_active   BOOLEAN NOT NULL DEFAULT true,
    created_at  TIMESTAMPTZ NOT NULL DEFAULT NOW()
);
```

### 3.4 languages

```sql
CREATE TABLE languages (
    id          UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    code        VARCHAR(10) UNIQUE NOT NULL, -- en, te, ta, kn, ml
    name        VARCHAR(50) NOT NULL,        -- English, Telugu, Tamil, etc.
    native_name VARCHAR(50) NOT NULL,
    font_family VARCHAR(50),
    is_active   BOOLEAN NOT NULL DEFAULT true,
    created_at  TIMESTAMPTZ NOT NULL DEFAULT NOW()
);
```

### 3.5 articles

```sql
CREATE TABLE articles (
    id                    UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    headline              VARCHAR(255) NOT NULL,
    summary               TEXT NOT NULL,
    content               TEXT NOT NULL,
    language              VARCHAR(10) NOT NULL DEFAULT 'en',
    status                article_status NOT NULL DEFAULT 'draft',
    reporter_id           UUID NOT NULL REFERENCES reporters(id),
    editor_id             UUID REFERENCES editors(id),
    category_id           UUID NOT NULL REFERENCES categories(id),
    district_id           UUID NOT NULL REFERENCES districts(id),
    state_id              UUID NOT NULL REFERENCES states(id),
    location              GEOGRAPHY(Point, 4326),
    is_breaking           BOOLEAN NOT NULL DEFAULT false,
    is_verified           BOOLEAN NOT NULL DEFAULT false,
    published_at          TIMESTAMPTZ,
    scheduled_at          TIMESTAMPTZ,
    estimated_read_time   INTEGER, -- minutes, calculated from word count
    word_count            INTEGER,
    view_count            INTEGER NOT NULL DEFAULT 0,
    like_count            INTEGER NOT NULL DEFAULT 0,
    comment_count         INTEGER NOT NULL DEFAULT 0,
    share_count           INTEGER NOT NULL DEFAULT 0,
    bookmark_count         INTEGER NOT NULL DEFAULT 0,
    -- AI-generated fields
    ai_summary            TEXT,
    ai_tags               TEXT[] DEFAULT '{}',
    ai_categories         JSONB,
    ai_grammar_score      DECIMAL(5,2),
    ai_headline_score     DECIMAL(5,2),
    -- Rejection/review
    rejection_reason      TEXT,
    editor_notes          TEXT,
    -- Timestamps
    created_at            TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at            TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    deleted_at            TIMESTAMPTZ
);

CREATE TYPE article_status AS ENUM (
    'draft', 'pending', 'approved', 'rejected', 'changes_requested', 'published', 'archived'
);

-- Indexes
CREATE UNIQUE INDEX idx_articles_slug ON articles((LOWER(REPLACE(headline, ' ', '-')))) WHERE deleted_at IS NULL;
CREATE INDEX idx_articles_status ON articles(status) WHERE deleted_at IS NULL;
CREATE INDEX idx_articles_published ON articles(published_at DESC) WHERE status = 'published' AND deleted_at IS NULL;
CREATE INDEX idx_articles_reporter ON articles(reporter_id) WHERE deleted_at IS NULL;
CREATE INDEX idx_articles_category ON articles(category_id) WHERE deleted_at IS NULL;
CREATE INDEX idx_articles_district ON articles(district_id) WHERE deleted_at IS NULL;
CREATE INDEX idx_articles_state ON articles(state_id) WHERE deleted_at IS NULL;
CREATE INDEX idx_articles_district_category ON articles(district_id, category_id) WHERE status = 'published';
CREATE INDEX idx_articles_breaking ON articles(is_breaking, published_at DESC) WHERE is_breaking = true AND status = 'published';
CREATE INDEX idx_articles_featured ON articles(published_at DESC) WHERE is_verified = true AND status = 'published';
CREATE INDEX idx_articles_geo ON articles USING GIST(location) WHERE location IS NOT NULL;
CREATE INDEX idx_articles_fts ON articles USING GIN(to_tsvector('english', headline || ' ' || COALESCE(summary, '')));
```

### 3.6 article_media

```sql
CREATE TABLE article_media (
    id           UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    article_id   UUID NOT NULL REFERENCES articles(id) ON DELETE CASCADE,
    type         media_type NOT NULL,
    filename     VARCHAR(255) NOT NULL,
    storage_path VARCHAR(500) NOT NULL,
    mime_type    VARCHAR(100) NOT NULL,
    size_bytes   BIGINT NOT NULL,
    width        INTEGER,
    height       INTEGER,
    duration_sec INTEGER,
    caption      TEXT,
    sort_order   INTEGER NOT NULL DEFAULT 0,
    is_cover     BOOLEAN NOT NULL DEFAULT false,
    created_at   TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TYPE media_type AS ENUM ('image', 'video', 'audio');

CREATE INDEX idx_article_media_article ON article_media(article_id, sort_order);
CREATE INDEX idx_article_media_type ON article_media(type);
```

### 3.7 article_tags

```sql
CREATE TABLE article_tags (
    id         UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    article_id UUID NOT NULL REFERENCES articles(id) ON DELETE CASCADE,
    tag        VARCHAR(50) NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    source     tag_source NOT NULL DEFAULT 'ai' -- ai | editor | reporter
);

CREATE TYPE tag_source AS ENUM ('ai', 'editor', 'reporter');

CREATE UNIQUE INDEX idx_article_tags_unique ON article_tags(article_id, tag);
CREATE INDEX idx_article_tags_tag ON article_tags(tag);
CREATE INDEX idx_article_tags_article ON article_tags(article_id);
```

---

## 4. Engagement Tables

### 4.1 comments

```sql
CREATE TABLE comments (
    id          UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    article_id  UUID NOT NULL REFERENCES articles(id) ON DELETE CASCADE,
    user_id     UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    parent_id   UUID REFERENCES comments(id) ON DELETE CASCADE,
    body        TEXT NOT NULL,
    is_flagged  BOOLEAN NOT NULL DEFAULT false,
    is_approved BOOLEAN NOT NULL DEFAULT true,
    ai_score    DECIMAL(3,2),  -- toxicity score 0-1
    created_at  TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at  TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    deleted_at  TIMESTAMPTZ
);

CREATE INDEX idx_comments_article ON comments(article_id, created_at DESC) WHERE deleted_at IS NULL;
CREATE INDEX idx_comments_parent ON comments(parent_id) WHERE parent_id IS NOT NULL;
CREATE INDEX idx_comments_user ON comments(user_id);
CREATE INDEX idx_comments_flagged ON comments(is_flagged) WHERE is_flagged = true AND deleted_at IS NULL;
```

### 4.2 bookmarks

```sql
CREATE TABLE bookmarks (
    id         UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id    UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    article_id UUID NOT NULL REFERENCES articles(id) ON DELETE CASCADE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE UNIQUE INDEX idx_bookmarks_user_article ON bookmarks(user_id, article_id);
CREATE INDEX idx_bookmarks_user ON bookmarks(user_id, created_at DESC);
```

### 4.3 article_likes

```sql
CREATE TABLE article_likes (
    id         UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id    UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    article_id UUID NOT NULL REFERENCES articles(id) ON DELETE CASCADE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE UNIQUE INDEX idx_likes_user_article ON article_likes(user_id, article_id);
CREATE INDEX idx_likes_article ON article_likes(article_id);
```

### 4.4 article_views

```sql
CREATE TABLE article_views (
    id            UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id       UUID REFERENCES users(id) ON DELETE SET NULL,
    article_id    UUID NOT NULL REFERENCES articles(id) ON DELETE CASCADE,
    session_id    VARCHAR(255),
    time_spent_sec INTEGER,
    scroll_depth  DECIMAL(5,2),  -- 0-100 percentage
    referrer      VARCHAR(500),
    created_at    TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX idx_views_article ON article_views(article_id, created_at);
CREATE INDEX idx_views_user ON article_views(user_id);
CREATE INDEX idx_views_date ON article_views(DATE(created_at));
```

---

## 5. Notification Tables

### 5.1 notifications

```sql
CREATE TABLE notifications (
    id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id         UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    article_id      UUID REFERENCES articles(id) ON DELETE SET NULL,
    type            notification_type NOT NULL,
    title           VARCHAR(255) NOT NULL,
    body            TEXT NOT NULL,
    deep_link       VARCHAR(500),
    priority        notification_priority NOT NULL DEFAULT 'normal',
    status          notification_status NOT NULL DEFAULT 'pending',
    scheduled_at    TIMESTAMPTZ,
    sent_at         TIMESTAMPTZ,
    delivered_at    TIMESTAMPTZ,
    created_at      TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    expires_at      TIMESTAMPTZ
);

CREATE TYPE notification_type AS ENUM (
    'breaking', 'district_alert', 'category_alert',
    'editor_assignment', 'article_approved', 'article_rejected',
    'daily_digest', 'weekly_digest', 'comment_reply', 'custom'
);

CREATE TYPE notification_priority AS ENUM ('critical', 'high', 'normal', 'low');
CREATE TYPE notification_status AS ENUM ('pending', 'sending', 'sent', 'delivered', 'read', 'dismissed', 'failed', 'expired');

CREATE INDEX idx_notifications_user ON notifications(user_id, created_at DESC);
CREATE INDEX idx_notifications_status ON notifications(status);
CREATE INDEX idx_notifications_scheduled ON notifications(scheduled_at) WHERE status = 'pending';
CREATE INDEX idx_notifications_type ON notifications(type, created_at DESC);
```

### 5.2 notification_topics

```sql
CREATE TABLE notification_topics (
    id            UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id       UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    topic_type    topic_type NOT NULL,
    topic_value   VARCHAR(100) NOT NULL,
    subscribed_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    unsubscribed_at TIMESTAMPTZ
);

CREATE TYPE topic_type AS ENUM (
    'breaking', 'category', 'district', 'reporter', 'language'
);

CREATE UNIQUE INDEX idx_topics_user_type_value ON notification_topics(user_id, topic_type, topic_value)
    WHERE unsubscribed_at IS NULL;
```

### 5.3 notification_deliveries

```sql
CREATE TABLE notification_deliveries (
    id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    notification_id UUID NOT NULL REFERENCES notifications(id) ON DELETE CASCADE,
    channel         delivery_channel NOT NULL,
    provider        VARCHAR(50),
    provider_id     VARCHAR(255),
    status          delivery_status NOT NULL DEFAULT 'pending',
    error_message   TEXT,
    retry_count     INTEGER NOT NULL DEFAULT 0,
    max_retries     INTEGER NOT NULL DEFAULT 3,
    sent_at         TIMESTAMPTZ,
    created_at      TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TYPE delivery_channel AS ENUM ('push', 'sms', 'email', 'in_app');
CREATE TYPE delivery_status AS ENUM ('pending', 'sent', 'delivered', 'failed', 'bounced');

CREATE INDEX idx_deliveries_notification ON notification_deliveries(notification_id);
CREATE INDEX idx_deliveries_status ON notification_deliveries(status);
CREATE INDEX idx_deliveries_provider ON notification_deliveries(provider_id) WHERE provider_id IS NOT NULL;
```

### 5.4 notification_reads

```sql
CREATE TABLE notification_reads (
    id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    notification_id UUID NOT NULL REFERENCES notifications(id) ON DELETE CASCADE,
    user_id         UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    read_at         TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE UNIQUE INDEX idx_notif_reads_user_notif ON notification_reads(notification_id, user_id);
```

---

## 6. System Tables

### 6.1 audit_logs

```sql
CREATE TABLE audit_logs (
    id          UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    actor_id    UUID,
    actor_type  VARCHAR(20) NOT NULL, -- user | reporter | editor | system
    action      VARCHAR(50) NOT NULL,
    resource    VARCHAR(50) NOT NULL,
    resource_id UUID,
    old_values  JSONB,
    new_values  JSONB,
    ip_address  INET,
    user_agent  TEXT,
    created_at  TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX idx_audit_actor ON audit_logs(actor_id, created_at DESC);
CREATE INDEX idx_audit_resource ON audit_logs(resource, resource_id, created_at DESC);
CREATE INDEX idx_audit_action ON audit_logs(action, created_at DESC);
CREATE INDEX idx_audit_created ON audit_logs(created_at DESC);

-- Partition by month for performance
CREATE TABLE audit_logs_2026_01 PARTITION OF audit_logs
    FOR VALUES FROM ('2026-01-01') TO ('2026-02-01');
```

### 6.2 advertisements

```sql
CREATE TABLE advertisements (
    id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    title           VARCHAR(255) NOT NULL,
    type            ad_type NOT NULL,
    image_url       VARCHAR(500) NOT NULL,
    target_url      VARCHAR(500),
    position        ad_position NOT NULL,
    district_id     UUID REFERENCES districts(id),
    category_id     UUID REFERENCES categories(id),
    start_at        TIMESTAMPTZ NOT NULL,
    end_at          TIMESTAMPTZ NOT NULL,
    priority        INTEGER NOT NULL DEFAULT 0,
    impressions     INTEGER NOT NULL DEFAULT 0,
    clicks          INTEGER NOT NULL DEFAULT 0,
    is_active       BOOLEAN NOT NULL DEFAULT true,
    created_by      UUID,
    created_at      TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TYPE ad_type AS ENUM ('banner', 'native', 'interstitial', 'video');
CREATE TYPE ad_position AS ENUM ('feed_top', 'feed_mid', 'article_bottom', 'sidebar');

CREATE INDEX idx_ads_active ON advertisements(is_active, start_at, end_at);
CREATE INDEX idx_ads_position ON advertisements(position);
```

### 6.3 settings

```sql
CREATE TABLE settings (
    id          UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    key         VARCHAR(100) UNIQUE NOT NULL,
    value       JSONB NOT NULL,
    type        setting_type NOT NULL DEFAULT 'string',
    description TEXT,
    updated_by  UUID,
    updated_at  TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TYPE setting_type AS ENUM ('string', 'number', 'boolean', 'json');
```

---

## 7. Full-Text Search Triggers

```sql
-- Trigger to sync articles to OpenSearch
CREATE OR REPLACE FUNCTION article_search_trigger()
RETURNS TRIGGER AS $$
BEGIN
  -- This calls a webhook to OpenSearch indexer
  PERFORM pg_notify('article_changed', row_to_json(NEW)::text);
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER article_search_trigger
AFTER INSERT OR UPDATE OR DELETE ON articles
FOR EACH ROW EXECUTE FUNCTION article_search_trigger();
```

---

## 8. Materialised Views

### 8.1 Daily Article Metrics

```sql
CREATE MATERIALIZED VIEW daily_article_metrics AS
SELECT
    DATE(a.published_at)                    AS date,
    a.category_id,
    a.district_id,
    a.reporter_id,
    COUNT(*)                                AS articles_published,
    SUM(a.view_count)                       AS total_views,
    SUM(a.share_count)                      AS total_shares,
    AVG(a.ai_grammar_score)                 AS avg_grammar_score
FROM articles a
WHERE a.status = 'published'
  AND a.published_at >= NOW() - INTERVAL '90 days'
GROUP BY DATE(a.published_at), a.category_id, a.district_id, a.reporter_id;

CREATE UNIQUE INDEX idx_daily_article_metrics ON daily_article_metrics(date, category_id, district_id, reporter_id);
CREATE INDEX idx_daily_article_metrics_date ON daily_article_metrics(date DESC);

-- Refresh every hour
REFRESH MATERIALIZED VIEW CONCURRENTLY daily_article_metrics;
```

### 8.2 Reporter Performance

```sql
CREATE MATERIALIZED VIEW reporter_performance AS
SELECT
    r.id                                         AS reporter_id,
    r.name,
    r.district_id,
    r.approval_rate,
    COUNT(a.id)                                  AS total_articles,
    SUM(a.view_count)                            AS total_views,
    AVG(a.ai_grammar_score)                      AS avg_quality_score,
    MAX(a.published_at)                          AS last_article_at
FROM reporters r
LEFT JOIN articles a ON a.reporter_id = r.id AND a.status = 'published'
GROUP BY r.id, r.name, r.district_id, r.approval_rate;
```

---

## 9. Row Level Security

```sql
-- Reporters can only see their own draft articles
ALTER TABLE articles ENABLE ROW LEVEL SECURITY;

CREATE POLICY reporter_own_articles ON articles
    FOR SELECT TO authenticated_reporter
    USING (reporter_id = auth.uid());

-- Editors can see all articles in their district
CREATE POLICY editor_district_articles ON articles
    FOR SELECT TO authenticated_editor
    USING (district_id = (SELECT district_id FROM editors WHERE user_id = auth.uid()));

-- Users can only read published articles
CREATE POLICY user_read_published ON articles
    FOR SELECT TO authenticated_user
    USING (status = 'published');
```

---

*End of Phase 8 — next: Phase 9 REST APIs*