# Database Design Document - Way2News

## Document Version
- **Version**: 1.0
- **Date**: July 6, 2026
- **Status**: Draft
- **Author**: Senior Database Architect
- **Reviewers**: CTO, Principal Software Architect

---

## 1. Database Architecture Overview

Way2News employs a polyglot persistence architecture, selecting the optimal database technology for each use case. This approach maximizes performance, scalability, and maintainability while avoiding the limitations of a one-size-fits-all solution.

### Database Selection Matrix

| Use Case | Primary Database | Justification |
|----------|-----------------|---------------|
| **Transactional Data** (Users, Articles, Subscriptions) | PostgreSQL 16 | ACID compliance, rich data types, JSONB support |
| **Caching & Sessions** | Redis Cluster | Sub-millisecond reads, pub/sub, TTL support |
| **Full-Text Search** | OpenSearch/Elasticsearch | Advanced text search, faceting, geo-spatial |
| **Time-Series Data** (Analytics) | TimescaleDB | Time-based partitioning, efficient aggregations |
| **Vector Search** | pgvector + Weaviate | Semantic search, recommendation embeddings |
| **OLAP/Analytics** | ClickHouse | Columnar storage, fast aggregations |
| **Object Storage** | S3/CloudFront | Media files, scalability, CDN integration |

---

## 2. Database Design Principles

### 1. Database per Service
Each microservice owns its database schema, enabling independent scaling, deployment, and technology choices.

### 2. Eventual Consistency
Non-critical operations accept eventual consistency for better availability and partition tolerance.

### 3. Data Partitioning Strategy
- **Horizontal Partitioning (Sharding)**: By geographic region
- **Vertical Partitioning**: Separate hot/cold data
- **Temporal Partitioning**: Time-based data archiving

### 4. Schema Versioning
All schema changes managed via version-controlled migration scripts (Knex.js/TypeORM migrations).

### 5. Indexing Strategy
- Primary keys on all tables
- Foreign key indexes for joins
- Composite indexes for common query patterns
- GIN/GIST indexes for full-text and geo-spatial queries
- Partial indexes for filtered queries

---

## 3. Entity-Relationship Diagram

```
┌──────────────┐
│   Regions    │
└──────┬───────┘
       │ 1
       │
       │ *
┌──────▼───────────────────────────────────────────┐
│                   Users                          │
└──────┬───────────────────────────────────────────┘
       │
       │ *
       ├────────────────┬────────────────┐
       │                │                │
┌──────▼──────┐  ┌──────▼──────┐  ┌──────▼──────────┐
│  Profiles   │  │Preferences │  │  Subscriptions  │
└─────────────┘  └────────────┘  └────────────────┘
                                          │
                                    ┌─────▼──────┐
                                    │  Payments  │
                                    └────────────┘

┌──────────────┐
│ Publishers   │
└──────┬───────┘
       │ 1
       │ *
┌──────▼───────────────────────────────────────────┐
│                  Articles                         │
└──────┬───────────────────────────────────────────┘
       │
       ├──────────┬──────────┬──────────┬─────────┐
       │          │          │          │         │
┌──────▼─────┐ ┌──▼────┐ ┌──▼────┐ ┌──▼────┐ ┌▼────────┐
│ Categories │ │ Tags  │ │Media  │ │Comments│ │ Reading │
└────────────┘ └───────┘ └───────┘ └────────┘ │ History │
                                               └─────────┘

┌───────────────────────────────────────────────────────────┐
│                  Shared Entities                          │
├───────────────────────────────────────────────────────────┤
│  Notifications │ SavedArticles │ RevenueShares │ Sessions │
└───────────────────────────────────────────────────────────┘
```

---

## 4. Core Entity Specifications

### User Service Schema

#### users
```sql
CREATE TABLE users (
    -- Primary Key
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),

    -- Authentication
    email VARCHAR(255) UNIQUE NOT NULL,
    phone VARCHAR(20) UNIQUE,
    username VARCHAR(50) UNIQUE,
    password_hash VARCHAR(255),

    -- Profile
    first_name VARCHAR(100),
    last_name VARCHAR(100),
    avatar_url TEXT,
    bio TEXT,

    -- Location
    region_id UUID NOT NULL REFERENCES regions(id),
    timezone VARCHAR(50) DEFAULT 'UTC',
    language_code CHAR(2) DEFAULT 'en',

    -- Status
    email_verified BOOLEAN DEFAULT FALSE,
    phone_verified BOOLEAN DEFAULT FALSE,
    status VARCHAR(20) DEFAULT 'active', -- active, suspended, deleted
    last_login_at TIMESTAMPTZ,

    -- Metadata
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW(),
    deleted_at TIMESTAMPTZ,
    created_by UUID REFERENCES users(id),
    updated_by UUID REFERENCES users(id),

    -- Constraints
    CONSTRAINT valid_email CHECK (email ~* '^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$'),
    CONSTRAINT valid_username CHECK (username ~* '^[a-zA-Z0-9_]{3,30}$')
);

-- Indexes
CREATE INDEX idx_users_email ON users(email) WHERE deleted_at IS NULL;
CREATE INDEX idx_users_region ON users(region_id) WHERE status = 'active';
CREATE INDEX idx_users_username ON users(username) WHERE deleted_at IS NULL;
CREATE INDEX idx_users_created_at ON users(created_at DESC);
```

#### user_preferences
```sql
CREATE TABLE user_preferences (
    user_id UUID PRIMARY KEY REFERENCES users(id) ON DELETE CASCADE,

    -- Content Preferences
    interests JSONB DEFAULT '[]', -- ["politics", "sports", "tech"]
    subscribed_categories UUID[] DEFAULT '{}',
    blocked_sources UUID[] DEFAULT '{}',
    muted_keywords TEXT[] DEFAULT '{}',

    -- Notification Settings
    notification_settings JSONB DEFAULT '{}',
    -- {
    --   "breakingNews": true,
    --   "dailyDigest": true,
    --   "emailDigest": "daily",
    --   "pushEnabled": true,
    --   "smsEnabled": false
    -- }

    -- UI Preferences
    theme VARCHAR(20) DEFAULT 'light', -- light, dark, auto
    font_size VARCHAR(10) DEFAULT 'medium', -- small, medium, large, xlarge
    text_to_speech BOOLEAN DEFAULT FALSE,
    motion_reduced BOOLEAN DEFAULT FALSE,
    high_contrast BOOLEAN DEFAULT FALSE,

    -- Reading Preferences
    articles_per_page INTEGER DEFAULT 20,
    autoplay_videos BOOLEAN DEFAULT FALSE,
    show_images BOOLEAN DEFAULT TRUE,

    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE INDEX idx_user_preferences_interests ON user_preferences USING GIN(interests);
```

#### sessions
```sql
CREATE TABLE sessions (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    device_id VARCHAR(255),
    device_type VARCHAR(20), -- mobile, desktop, tablet
    ip_address INET NOT NULL,
    user_agent TEXT,
    token_hash VARCHAR(255) NOT NULL,
    refresh_token_hash VARCHAR(255),
    expires_at TIMESTAMPTZ NOT NULL,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    last_used_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE INDEX idx_sessions_user_id ON sessions(user_id);
CREATE INDEX idx_sessions_expires ON sessions(expires_at);
CREATE INDEX idx_sessions_token ON sessions(token_hash);
```

#### mfa_methods
```sql
CREATE TABLE mfa_methods (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    type VARCHAR(20) NOT NULL, -- totp, sms, email, backup_codes
    secret VARCHAR(255),
    phone_number VARCHAR(20),
    backup_codes JSONB,
    enabled BOOLEAN DEFAULT FALSE,
    last_used_at TIMESTAMPTZ,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    verified_at TIMESTAMPTZ,

    UNIQUE(user_id, type)
);

CREATE INDEX idx_mfa_user_id ON mfa_methods(user_id) WHERE enabled = TRUE;
```

### Content Service Schema

#### regions
```sql
CREATE TABLE regions (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),

    -- Geographic Info
    name VARCHAR(100) NOT NULL,
    slug VARCHAR(100) UNIQUE NOT NULL,
    country_code CHAR(2) NOT NULL,
    state_province VARCHAR(100),
    city VARCHAR(100),
    zip_codes TEXT[],

    -- Geo Data
    centroid GEOGRAPHY(POINT, 4326),
    boundary GEOGRAPHY(MULTIPOLYGON, 4326),

    -- Localization
    timezone VARCHAR(50) NOT NULL,
    language_code CHAR(2) DEFAULT 'en',
    currency_code CHAR(3) DEFAULT 'USD',

    -- Status
    active BOOLEAN DEFAULT TRUE,
    population_estimate INTEGER,

    -- Metadata
    metadata JSONB DEFAULT '{}',
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE INDEX idx_regions_country ON regions(country_code) WHERE active = TRUE;
CREATE INDEX idx_regions_active ON regions(active) WHERE active = TRUE;
CREATE INDEX idx_regions_centroid ON regions USING GIST(centroid);
```

#### publishers
```sql
CREATE TABLE publishers (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),

    -- Basic Info
    name VARCHAR(255) NOT NULL,
    slug VARCHAR(255) UNIQUE NOT NULL,
    description TEXT,
    website_url TEXT,
    logo_url TEXT,
    cover_image_url TEXT,

    -- Contact
    contact_email VARCHAR(255) NOT NULL,
    contact_phone VARCHAR(20),
    address JSONB,

    -- Verification
    verified BOOLEAN DEFAULT FALSE,
    verification_date TIMESTAMPTZ,
    verification_notes TEXT,

    -- Settings
    region_id UUID NOT NULL REFERENCES regions(id),
    subscription_enabled BOOLEAN DEFAULT TRUE,
    comments_enabled BOOLEAN DEFAULT TRUE,

    -- Monetization
    revenue_share_rate DECIMAL(5,2) DEFAULT 70.00, -- 70% to publisher
    stripe_account_id VARCHAR(255),

    -- Status
    status VARCHAR(20) DEFAULT 'pending', -- pending, active, suspended
    banned_at TIMESTAMPTZ,
    ban_reason TEXT,

    -- Metadata
    metadata JSONB DEFAULT '{}',
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE INDEX idx_publishers_region ON publishers(region_id) WHERE status = 'active';
CREATE INDEX idx_publishers_status ON publishers(status);
```

#### users (Publisher Authors)
```sql
-- Extends users table with author/publisher relationship
CREATE TABLE publisher_authors (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID NOT NULL REFERENCES users(id),
    publisher_id UUID NOT NULL REFERENCES publishers(id),
    role VARCHAR(20) NOT NULL, -- admin, editor, author, contributor
    permissions JSONB DEFAULT '{}',
    invited_by UUID REFERENCES users(id),
    invited_at TIMESTAMPTZ,
    joined_at TIMESTAMPTZ,
    left_at TIMESTAMPTZ,

    UNIQUE(user_id, publisher_id)
);

CREATE INDEX idx_publisher_authors_user ON publisher_authors(user_id);
CREATE INDEX idx_publisher_authors_publisher ON publisher_authors(publisher_id);
```

#### categories
```sql
CREATE TABLE categories (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),

    -- Basic Info
    name VARCHAR(100) NOT NULL,
    slug VARCHAR(100) UNIQUE NOT NULL,
    description TEXT,
    icon_url TEXT,
    color_hex VARCHAR(7),

    -- Hierarchy
    parent_id UUID REFERENCES categories(id),
    level INTEGER DEFAULT 0,
    sort_order INTEGER DEFAULT 0,

    -- Settings
    active BOOLEAN DEFAULT TRUE,
    featured BOOLEAN DEFAULT FALSE,

    -- SEO
    meta_title VARCHAR(255),
    meta_description TEXT,

    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE INDEX idx_categories_parent ON categories(parent_id) WHERE active = TRUE;
CREATE INDEX idx_categories_slug ON categories(slug);
CREATE INDEX idx_categories_active ON categories(active, sort_order);
```

#### tags
```sql
CREATE TABLE tags (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),

    -- Basic Info
    name VARCHAR(100) NOT NULL,
    slug VARCHAR(100) UNIQUE NOT NULL,
    description TEXT,

    -- Usage Stats
    usage_count INTEGER DEFAULT 0,

    -- Status
    active BOOLEAN DEFAULT TRUE,

    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE INDEX idx_tags_slug ON tags(slug);
CREATE INDEX idx_tags_usage ON tags(usage_count DESC) WHERE active = TRUE;
```

#### articles
```sql
CREATE TABLE articles (
    -- Primary Key
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),

    -- Content
    title VARCHAR(500) NOT NULL,
    slug VARCHAR(500) NOT NULL,
    subtitle VARCHAR(500),
    excerpt TEXT,
    content TEXT NOT NULL,
    content_html TEXT,

    -- Authorship
    author_id UUID NOT NULL REFERENCES users(id),
    publisher_id UUID NOT NULL REFERENCES publishers(id),

    -- Classification
    region_id UUID NOT NULL REFERENCES regions(id),
    category_id UUID NOT NULL REFERENCES categories(id),

    -- Tags (Many-to-Many)
    tag_ids UUID[] DEFAULT '{}',

    -- Media
    featured_image_url TEXT,
    featured_image_alt TEXT,
    gallery_urls TEXT[],
    video_url TEXT,
    audio_url TEXT,

    -- Status & Priority
    status VARCHAR(20) NOT NULL DEFAULT 'draft', -- draft, pending_review, approved, published, archived, deleted
    priority INTEGER DEFAULT 0, -- Higher = more important
    featured BOOLEAN DEFAULT FALSE,
    breaking BOOLEAN DEFAULT FALSE,
    sticky BOOLEAN DEFAULT FALSE,

    -- Timestamps
    published_at TIMESTAMPTZ,
    scheduled_at TIMESTAMPTZ,
    unpublished_at TIMESTAMPTZ,

    -- Engagement Metrics
    views_count INTEGER DEFAULT 0,
    unique_views_count INTEGER DEFAULT 0,
    likes_count INTEGER DEFAULT 0,
    comments_count INTEGER DEFAULT 0,
    shares_count INTEGER DEFAULT 0,
    bookmarks_count INTEGER DEFAULT 0,
    avg_read_time_seconds INTEGER,
    bounce_rate DECIMAL(5,2),

    -- Quality & Verification
    fact_checked BOOLEAN DEFAULT FALSE,
    fact_check_score DECIMAL(3,2), -- 0-100
    fact_check_notes TEXT,
    edited BOOLEAN DEFAULT FALSE,
    edited_at TIMESTAMPTZ,

    -- Source Attribution
    source_url TEXT,
    source_name VARCHAR(255),
    original_published_at TIMESTAMPTZ,

    -- SEO
    seo_title VARCHAR(255),
    seo_description TEXT,
    seo_keywords TEXT[],
    canonical_url TEXT,
    seo_meta JSONB DEFAULT '{}',

    -- Monetization
    premium_content BOOLEAN DEFAULT FALSE,
    ad_enabled BOOLEAN DEFAULT TRUE,

    -- Metadata
    metadata JSONB DEFAULT '{}',
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW(),
    deleted_at TIMESTAMPTZ,

    -- Audit
    created_by UUID REFERENCES users(id),
    updated_by UUID REFERENCES users(id),

    -- Constraints
    CONSTRAINT valid_status CHECK (status IN ('draft', 'pending_review', 'approved', 'published', 'archived', 'deleted')),
    CONSTRAINT valid_priority CHECK (priority >= 0 AND priority <= 100),
    CONSTRAINT valid_fact_check CHECK (fact_check_score IS NULL OR (fact_check_score >= 0 AND fact_check_score <= 100))
);

-- Unique constraint for slug per region
CREATE UNIQUE INDEX idx_articles_slug_region ON articles(region_id, slug) WHERE deleted_at IS NULL;

-- Indexes for common queries
CREATE INDEX idx_articles_published_at ON articles(published_at DESC NULLS LAST) WHERE status = 'published';
CREATE INDEX idx_articles_region_category ON articles(region_id, category_id, published_at DESC) WHERE status = 'published';
CREATE INDEX idx_articles_author ON articles(author_id, published_at DESC) WHERE status = 'published';
CREATE INDEX idx_articles_publisher ON articles(publisher_id, published_at DESC) WHERE status = 'published';
CREATE INDEX idx_articles_breaking ON articles(published_at DESC) WHERE breaking = TRUE AND status = 'published';
CREATE INDEX idx_articles_featured ON articles(published_at DESC) WHERE featured = TRUE AND status = 'published';
CREATE INDEX idx_articles_tags ON articles USING GIN(tag_ids);
CREATE INDEX idx_articles_created_at ON articles(created_at DESC);

-- Full-text search index
CREATE INDEX idx_articles_fts ON articles USING GIN(
    to_tsvector('english', title || ' ' || COALESCE(excerpt, '') || ' ' || COALESCE(content, ''))
);

-- JSONB index for metadata queries
CREATE INDEX idx_articles_metadata ON articles USING GIN(metadata);
```

#### media_assets
```sql
CREATE TABLE media_assets (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),

    -- Associations
    article_id UUID REFERENCES articles(id) ON DELETE CASCADE,
    uploaded_by UUID REFERENCES users(id),

    -- Asset Info
    type VARCHAR(20) NOT NULL, -- image, video, audio, infographic
    mime_type VARCHAR(100) NOT NULL,
    file_size INTEGER, -- in bytes
    width INTEGER,
    height INTEGER,
    duration INTEGER, -- seconds for video/audio

    -- URLs
    url TEXT NOT NULL,
    thumbnail_url TEXT,
    cdn_url TEXT,

    -- Metadata
    alt_text TEXT,
    caption TEXT,
    credit TEXT,
    metadata JSONB DEFAULT '{}',

    created_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE INDEX idx_media_assets_article ON media_assets(article_id);
CREATE INDEX idx_media_assets_type ON media_assets(type);
```

#### comments
```sql
CREATE TABLE comments (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),

    -- Associations
    article_id UUID NOT NULL REFERENCES articles(id) ON DELETE CASCADE,
    user_id UUID NOT NULL REFERENCES users(id),
    parent_id UUID REFERENCES comments(id) ON DELETE CASCADE,

    -- Content
    content TEXT NOT NULL,

    -- Status
    status VARCHAR(20) DEFAULT 'pending', -- pending, approved, flagged, hidden, deleted
    flagged_reason TEXT,
    flagged_at TIMESTAMPTZ,
    reviewed_by UUID REFERENCES users(id),
    reviewed_at TIMESTAMPTZ,

    -- Engagement
    likes_count INTEGER DEFAULT 0,
    replies_count INTEGER DEFAULT 0,

    -- Metadata
    metadata JSONB DEFAULT '{}',
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW(),
    deleted_at TIMESTAMPTZ,

    -- Constraints
    CONSTRAINT valid_status CHECK (status IN ('pending', 'approved', 'flagged', 'hidden', 'deleted'))
);

-- Indexes
CREATE INDEX idx_comments_article ON comments(article_id, created_at DESC) WHERE status = 'approved';
CREATE INDEX idx_comments_user ON comments(user_id, created_at DESC);
CREATE INDEX idx_comments_parent ON comments(parent_id) WHERE parent_id IS NOT NULL;
CREATE INDEX idx_comments_status ON comments(status, flagged_at) WHERE status IN ('flagged', 'pending');
```

#### article_saves (Bookmarks)
```sql
CREATE TABLE article_saves (
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    article_id UUID NOT NULL REFERENCES articles(id) ON DELETE CASCADE,
    folder VARCHAR(50) DEFAULT 'default',
    notes TEXT,

    created_at TIMESTAMPTZ DEFAULT NOW(),

    PRIMARY KEY (user_id, article_id)
);

CREATE INDEX idx_article_saves_user ON article_saves(user_id, created_at DESC);
CREATE INDEX idx_article_saves_article ON article_saves(article_id);
```

### Analytics Service Schema

#### reading_history (TimescaleDB)
```sql
CREATE TABLE reading_history (
    user_id UUID NOT NULL,
    article_id UUID NOT NULL,
    region_id UUID NOT NULL,

    -- Timing
    started_at TIMESTAMPTZ DEFAULT NOW(),
    ended_at TIMESTAMPTZ,
    time_to_first_click INTEGER, -- seconds

    -- Engagement
    read_percent INTEGER, -- 0-100
    scroll_depth INTEGER, -- pixels
    time_spent_seconds INTEGER,

    -- Context
    device_type VARCHAR(20),
    browser VARCHAR(50),
    os VARCHAR(50),
    referrer TEXT,
    utm_source VARCHAR(100),
    utm_medium VARCHAR(50),
    utm_campaign VARCHAR(100),

    PRIMARY KEY (user_id, article_id, started_at)
);

-- TimescaleDB hypertable
SELECT create_hypertable('reading_history', 'started_at', chunk_time_interval => INTERVAL '1 day');

-- Indexes for common queries
CREATE INDEX idx_reading_history_article ON reading_history(article_id, started_at DESC);
CREATE INDEX idx_reading_history_user ON reading_history(user_id, started_at DESC);
CREATE INDEX idx_reading_history_region ON reading_history(region_id, started_at DESC);
```

#### page_views
```sql
CREATE TABLE page_views (
    id UUID DEFAULT gen_random_uuid(),
    user_id UUID,
    session_id UUID,

    -- Page Info
    page_url TEXT NOT NULL,
    page_title TEXT,

    -- Timing
    timestamp TIMESTAMPTZ DEFAULT NOW(),
    time_on_page INTEGER, -- seconds

    -- Context
    device_type VARCHAR(20),
    browser VARCHAR(50),
    os VARCHAR(50),
    referrer TEXT,
    country_code CHAR(2),
    region_id UUID,

    PRIMARY KEY (id, timestamp)
);

SELECT create_hypertable('page_views', 'timestamp', chunk_time_interval => INTERVAL '1 day');
CREATE INDEX idx_page_views_timestamp ON page_views(timestamp DESC);
```

### Monetization Service Schema

#### subscription_plans
```sql
CREATE TABLE subscription_plans (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),

    -- Plan Details
    name VARCHAR(100) NOT NULL,
    slug VARCHAR(100) UNIQUE NOT NULL,
    description TEXT,

    -- Pricing (in cents)
    price_monthly INTEGER NOT NULL,
    price_annual INTEGER NOT NULL,
    price_monthly_display VARCHAR(50), -- e.g., "$9.99"
    price_annual_display VARCHAR(50),

    -- Stripe Integration
    stripe_price_id_monthly VARCHAR(255),
    stripe_price_id_annual VARCHAR(255),
    stripe_product_id VARCHAR(255),

    -- Features
    features JSONB NOT NULL DEFAULT '[]',
    -- [
    --   { "name": "Ad-free", "included": true },
    --   { "name": "Unlimited articles", "included": true },
    --   { "name": "Offline reading", "included": true }
    -- ]

    -- Limits
    max_articles_per_day INTEGER,

    -- Trial
    trial_days INTEGER DEFAULT 0,

    -- Display
    active BOOLEAN DEFAULT TRUE,
    featured BOOLEAN DEFAULT FALSE,
    sort_order INTEGER DEFAULT 0,

    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);
```

#### subscriptions
```sql
CREATE TABLE subscriptions (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),

    -- Associations
    user_id UUID NOT NULL REFERENCES users(id),
    plan_id UUID NOT NULL REFERENCES subscription_plans(id),

    -- Stripe Integration
    stripe_subscription_id VARCHAR(255) UNIQUE,
    stripe_customer_id VARCHAR(255) NOT NULL,
    stripe_price_id VARCHAR(255),

    -- Status
    status VARCHAR(20) NOT NULL, -- active, canceled, past_due, incomplete, trialing
    cancel_at_period_end BOOLEAN DEFAULT FALSE,
    canceled_at TIMESTAMPTZ,

    -- Period
    current_period_start TIMESTAMPTZ NOT NULL,
    current_period_end TIMESTAMPTZ NOT NULL,
    trial_ends_at TIMESTAMPTZ,

    -- Metadata
    metadata JSONB DEFAULT '{}',
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE INDEX idx_subscriptions_user_id ON subscriptions(user_id);
CREATE INDEX idx_subscriptions_status ON subscriptions(status);
CREATE INDEX idx_subscriptions_period ON subscriptions(current_period_end);
CREATE INDEX idx_subscriptions_stripe ON subscriptions(stripe_subscription_id);
```

#### payments
```sql
CREATE TABLE payments (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),

    -- Associations
    user_id UUID NOT NULL REFERENCES users(id),
    subscription_id UUID REFERENCES subscriptions(id),

    -- Payment Details
    amount INTEGER NOT NULL, -- in cents
    currency CHAR(3) DEFAULT 'USD',
    tax_amount INTEGER DEFAULT 0,

    -- Stripe Integration
    stripe_payment_intent_id VARCHAR(255) UNIQUE,
    stripe_invoice_id VARCHAR(255),

    -- Status
    status VARCHAR(20) NOT NULL, -- pending, succeeded, failed, refunded
    failure_reason TEXT,

    -- Method
    payment_method VARCHAR(50), -- card, apple_pay, google_pay
    payment_method_last4 VARCHAR(4),
    payment_method_brand VARCHAR(50),

    -- Metadata
    description TEXT,
    metadata JSONB DEFAULT '{}',
    created_at TIMESTAMPTZ DEFAULT NOW(),
    paid_at TIMESTAMPTZ
);

CREATE INDEX idx_payments_user_id ON payments(user_id, created_at DESC);
CREATE INDEX idx_payments_subscription ON payments(subscription_id);
CREATE INDEX idx_payments_status ON payments(status);
CREATE INDEX idx_payments_stripe ON payments(stripe_payment_intent_id);
```

#### revenue_shares
```sql
CREATE TABLE revenue_shares (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),

    -- Associations
    publisher_id UUID NOT NULL REFERENCES publishers(id),
    article_id UUID NOT NULL REFERENCES articles(id),

    -- Period
    period_start DATE NOT NULL,
    period_end DATE NOT NULL,

    -- Revenue Type
    revenue_type VARCHAR(20) NOT NULL, -- ads, subscriptions, donations
    currency CHAR(3) DEFAULT 'USD',

    -- Amounts (in cents)
    gross_revenue INTEGER NOT NULL,
    platform_fee_rate DECIMAL(5,2) DEFAULT 30.00, -- 30% platform fee
    platform_fee INTEGER NOT NULL,
    publisher_share INTEGER NOT NULL,

    -- Payment Status
    status VARCHAR(20) DEFAULT 'pending', -- pending, processing, paid, failed
    paid_at TIMESTAMPTZ,
    stripe_transfer_id VARCHAR(255),

    -- Metadata
    metadata JSONB DEFAULT '{}',
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE INDEX idx_revenue_shares_publisher ON revenue_shares(publisher_id, period_start, period_end);
CREATE INDEX idx_revenue_shares_article ON revenue_shares(article_id);
CREATE INDEX idx_revenue_shares_period ON revenue_shares(period_start, period_end);
CREATE INDEX idx_revenue_shares_status ON revenue_shares(status);
```

### Moderation Service Schema

#### moderation_flags
```sql
CREATE TABLE moderation_flags (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),

    -- Content
    content_type VARCHAR(20) NOT NULL, -- article, comment, user
    content_id UUID NOT NULL,

    -- Reporter
    reporter_id UUID REFERENCES users(id),

    -- Flag Details
    reason VARCHAR(50) NOT NULL, -- spam, harassment, misinformation, inappropriate, other
    description TEXT,

    -- Status
    status VARCHAR(20) DEFAULT 'pending', -- pending, reviewing, resolved, dismissed
    resolved_by UUID REFERENCES users(id),
    resolved_at TIMESTAMPTZ,
    resolution_notes TEXT,

    -- Action Taken
    action_taken VARCHAR(50), -- none, warning, content_removed, user_suspended, user_banned

    -- AI Pre-screening
    ai_confidence_score DECIMAL(3,2),
    ai_suggested_action VARCHAR(50),

    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE INDEX idx_moderation_flags_content ON moderation_flags(content_type, content_id);
CREATE INDEX idx_moderation_flags_status ON moderation_flags(status, created_at DESC);
CREATE INDEX idx_moderation_flags_reporter ON moderation_flags(reporter_id);
```

---

## 5. Database Indexing Strategy

### Indexing Principles
1. **Query-First**: Indexes based on actual query patterns
2. **Covering Indexes**: Include all columns needed for query
3. **Partial Indexes**: Index subsets of data for better performance
4. **Composite Indexes**: Multi-column indexes for complex queries
5. **Avoid Over-Indexing**: Balance read performance vs write performance

### Critical Query Patterns & Indexes

#### User Feed Query
```sql
-- Get personalized feed for user
SELECT a.* FROM articles a
WHERE a.region_id = $1
  AND a.status = 'published'
  AND a.published_at <= NOW()
  AND a.category_id = ANY($2)
ORDER BY a.published_at DESC
LIMIT $3 OFFSET $4;

-- Required indexes
CREATE INDEX idx_articles_feed ON articles(region_id, category_id, published_at DESC)
WHERE status = 'published';
```

#### Article Search Query
```sql
-- Full-text search
SELECT a.*, ts_rank(to_tsvector('english', title || ' ' || content), query) as rank
FROM articles a, websearch_to_tsquery('english', $1) query
WHERE a.status = 'published'
  AND to_tsvector('english', title || ' ' || content) @@ query
ORDER BY rank DESC
LIMIT 20;

-- Required index
CREATE INDEX idx_articles_fts ON articles USING GIN(
    to_tsvector('english', title || ' ' || content)
);
```

#### User Reading History Query
```sql
-- Get user's reading history
SELECT a.* FROM articles a
JOIN reading_history rh ON a.id = rh.article_id
WHERE rh.user_id = $1
ORDER BY rh.started_at DESC
LIMIT 20;

-- Required indexes
CREATE INDEX idx_reading_history_user ON reading_history(user_id, started_at DESC);
```

---

## 6. Data Partitioning Strategy

### Vertical Partitioning
Separate frequently accessed columns from rarely accessed ones:

```sql
-- articles_main: Frequently accessed columns
CREATE TABLE articles_main (
    id UUID PRIMARY KEY,
    title VARCHAR(500) NOT NULL,
    slug VARCHAR(500) NOT NULL,
    status VARCHAR(20) NOT NULL,
    published_at TIMESTAMPTZ,
    region_id UUID NOT NULL,
    category_id UUID NOT NULL
);

-- articles_content: Large content columns
CREATE TABLE articles_content (
    id UUID PRIMARY KEY REFERENCES articles_main(id),
    content TEXT NOT NULL,
    content_html TEXT,
    excerpt TEXT
);

-- articles_metadata: Analytics and metadata
CREATE TABLE articles_metadata (
    id UUID PRIMARY KEY REFERENCES articles_main(id),
    views_count INTEGER DEFAULT 0,
    metadata JSONB DEFAULT '{}',
    seo_meta JSONB DEFAULT '{}'
);
```

### Horizontal Partitioning (Sharding)
Partition by region for geographic distribution:

```sql
-- Parent table
CREATE TABLE articles_regional (
    LIKE articles INCLUDING ALL
) PARTITION BY HASH (region_id);

-- Partitions
CREATE TABLE articles_regional_0 PARTITION OF articles_regional
    FOR VALUES WITH (MODULUS 4, REMAINDER 0);

CREATE TABLE articles_regional_1 PARTITION OF articles_regional
    FOR VALUES WITH (MODULUS 4, REMAINDER 1);

CREATE TABLE articles_regional_2 PARTITION OF articles_regional
    FOR VALUES WITH (MODULUS 4, REMAINDER 2);

CREATE TABLE articles_regional_3 PARTITION OF articles_regional
    FOR VALUES WITH (MODULUS 4, REMAINDER 3);
```

### Temporal Partitioning (TimescaleDB)
```sql
-- Create hypertable with daily chunks
SELECT create_hypertable('reading_history', 'started_at',
    chunk_time_interval => INTERVAL '1 day'
);

-- Data retention policy: Keep 90 days in hot storage
SELECT add_retention_policy('reading_history',
    INTERVAL '90 days'
);

-- Compress old data
SELECT add_compression_policy('reading_history',
    INTERVAL '7 days'
);
```

---

## 7. Data Migration Strategy

### Migration Principles
1. **Version Control**: All migrations in Git
2. **Idempotent**: Migrations can run multiple times safely
3. **Backward Compatible**: Old code works with new schema
4. **Zero Downtime**: No service interruption during migrations
5. **Rollback Ready**: Every migration has a rollback script

### Migration Workflow

```
1. Developer creates migration file
   ├─ migration_001_create_users_table.up.sql
   └─ migration_001_create_users_table.down.sql

2. Code review of migration

3. Automated testing
   ├─ Apply migration
   ├─ Run tests
   └─ Rollback migration

4. Deploy to staging
   ├─ Run migration
   └─ Validate schema

5. Deploy to production
   ├─ Run migration during low-traffic window
   ├─ Monitor for errors
   └─ Verify schema
```

### Example Migration
```sql
-- migration_002_add_premium_content.up.sql
ALTER TABLE articles
ADD COLUMN premium_content BOOLEAN DEFAULT FALSE,
ADD COLUMN ad_enabled BOOLEAN DEFAULT TRUE;

CREATE INDEX idx_articles_premium ON articles(premium_content, published_at)
WHERE status = 'published';

COMMENT ON COLUMN articles.premium_content IS 'Marks premium-only content';
```

```sql
-- migration_002_add_premium_content.down.sql
DROP INDEX IF EXISTS idx_articles_premium;

ALTER TABLE articles
DROP COLUMN IF EXISTS ad_enabled,
DROP COLUMN IF EXISTS premium_content;
```

---

## 8. Data Security & Privacy

### Encryption Strategy

#### Data at Rest
```sql
-- Enable transparent data encryption (TDE)
-- PostgreSQL: pgcrypto extension
CREATE EXTENSION IF NOT EXISTS pgcrypto;

-- Encrypt sensitive columns
CREATE TABLE sensitive_data (
    id UUID PRIMARY KEY,
    encrypted_ssn BYTEA, -- Encrypted Social Security Number
    encrypted_dob DATE, -- Encrypted Date of Birth
    encrypted_data JSONB -- Encrypted JSON data
);

-- Encryption function
CREATE OR REPLACE FUNCTION encrypt_data(data TEXT, key TEXT)
RETURNS BYTEA AS $$
BEGIN
    RETURN pgp_sym_encrypt(data, key);
END;
$$ LANGUAGE plpgsql;
```

#### Data in Transit
- TLS 1.3 for all database connections
- Certificate-based authentication
- Encrypted replication streams

### Data Masking
```sql
-- Mask sensitive data in non-production
CREATE OR REPLACE VIEW users_masked AS
SELECT
    id,
    email,
    LEFT(email, 3) || '***@***.' || RIGHT(email, 3) AS masked_email,
    first_name,
    LEFT(first_name, 1) || '***' AS masked_first_name,
    phone,
    '***-***-' || RIGHT(phone, 4) AS masked_phone
FROM users;
```

### GDPR Compliance
```sql
-- User data deletion (Right to be forgotten)
CREATE OR REPLACE FUNCTION delete_user_data(user_id UUID)
RETURNS VOID AS $$
BEGIN
    -- Anonymize instead of hard delete for analytics
    UPDATE users SET
        email = 'deleted_' || id || '@deleted.com',
        phone = NULL,
        first_name = 'Deleted',
        last_name = 'User',
        avatar_url = NULL,
        bio = NULL,
        status = 'deleted',
        deleted_at = NOW()
    WHERE id = delete_user_data.user_id;

    -- Delete associated data
    DELETE FROM sessions WHERE user_id = delete_user_data.user_id;
    DELETE FROM user_preferences WHERE user_id = delete_user_data.user_id;
    -- Note: Retain comments but anonymize author
    UPDATE comments SET content = '[Comment deleted]' WHERE user_id = delete_user_data.user_id;
END;
$$ LANGUAGE plpgsql;
```

---

## 9. Backup & Recovery Strategy

### Backup Types

#### Full Backup
```bash
# Daily full backup at 2 AM UTC
pg_dump -Fc -U postgres -d way2news_production > /backups/full_$(date +%Y%m%d).dump

# Compress and encrypt
gzip /backups/full_$(date +%Y%m%d).dump
gpg --encrypt /backups/full_$(date +%Y%m%d).dump.gz
```

#### Incremental Backup
```bash
# Continuous WAL archiving
wal_level = replica
archive_mode = on
archive_command = 'cp %p /archive/%f'
archive_timeout = 300  # 5 minutes
```

#### Point-in-Time Recovery (PITR)
```bash
# Restore to specific point in time
pg_ctl stop
rm -rf /var/lib/postgresql/data/*
pg_basebackup -D /var/lib/postgresql/data -X stream -P -U replicator
# Restore WAL files up to target time
pg_ctl start
```

### Backup Schedule
| Backup Type | Frequency | Retention | Storage |
|-------------|-----------|-----------|---------|
| **Full Backup** | Daily | 30 days | S3 Glacier |
| **WAL Archive** | Continuous | 7 days | S3 Standard |
| **Schema Backup** | On every migration | Permanent | Git |
| **Logical Backup** | Weekly | 90 days | S3 Glacier Deep |

### Recovery Time Objectives (RTO)
| Scenario | RTO | Procedure |
|----------|-----|-----------|
| **Single Table Loss** | 5 minutes | Restore from last backup |
| **Database Loss** | 30 minutes | Restore full backup + WAL |
| **Region Loss** | 4 hours | Failover to secondary region |

---

## 10. Performance Optimization

### Connection Pooling
```sql
-- PgBouncer Configuration
[databases]
way2news = host=localhost port=5432 dbname=way2news

[pgbouncer]
pool_mode = transaction
max_client_conn = 1000
default_pool_size = 25
min_pool_size = 10
reserve_pool_size = 5
```

### Query Optimization

#### Example: Optimized Feed Query
```sql
-- Bad: N+1 query problem
SELECT * FROM articles WHERE region_id = $1;
-- Then loop and query each article's author

-- Good: Single query with JOIN
SELECT
    a.id,
    a.title,
    a.excerpt,
    a.published_at,
    u.first_name || ' ' || u.last_name AS author_name,
    u.avatar_url AS author_avatar,
    c.name AS category_name,
    COUNT(DISTINCT rh.user_id) AS read_count
FROM articles a
JOIN users u ON a.author_id = u.id
JOIN categories c ON a.category_id = c.id
LEFT JOIN reading_history rh ON a.id = rh.article_id
WHERE a.region_id = $1
  AND a.status = 'published'
  AND a.published_at <= NOW()
GROUP BY a.id, u.first_name, u.last_name, u.avatar_url, c.name
ORDER BY a.published_at DESC
LIMIT 20;
```

#### Materialized Views
```sql
-- Materialized view for article stats
CREATE MATERIALIZED VIEW article_stats AS
SELECT
    a.id AS article_id,
    COUNT(DISTINCT rh.user_id) AS unique_readers,
    COUNT(rh.id) AS total_reads,
    AVG(rh.time_spent_seconds) AS avg_read_time,
    AVG(rh.read_percent) AS avg_read_percent
FROM articles a
LEFT JOIN reading_history rh ON a.id = rh.article_id
GROUP BY a.id;

-- Refresh periodically
CREATE INDEX idx_article_stats_id ON article_stats(article_id);
REFRESH MATERIALIZED VIEW CONCURRENTLY article_stats;
```

### Caching Strategy

```sql
-- Cache frequently accessed data in Redis
-- Key pattern: article:{id}
-- TTL: 1 hour
-- Invalidation: On article update

-- Example: Get article with caching
SELECT
    a.*,
    u.first_name || ' ' || u.last_name AS author_name,
    c.name AS category_name
FROM articles a
JOIN users u ON a.author_id = u.id
JOIN categories c ON a.category_id = c.id
WHERE a.id = $1;

-- Cache result in Redis for 3600 seconds
EXPIRE article:${article_id} 3600
```

---

## 11. Database Monitoring

### Key Metrics to Monitor

#### Performance Metrics
| Metric | Tool | Alert Threshold |
|--------|------|-----------------|
| **Query Response Time** | pg_stat_statements | P95 > 500ms |
| **Connections Used** | pg_stat_activity | > 80% of max |
| **Cache Hit Ratio** | pg_stat_database | < 95% |
| **Dead Tuples** | pg_stat_user_tables | > 10,000 |
| **Replication Lag** | pg_stat_replication | > 30 seconds |
| **Table Bloat** | pgstattuple | > 20% |

#### Health Checks
```sql
-- Database health check query
SELECT
    datname AS database,
    numbackends AS active_connections,
    xact_commit AS transactions_committed,
    xact_rollback AS transactions_rolled_back,
    ROUND(blks_hit::numeric / NULLIF(blks_hit + blks_read, 0) * 100, 2) AS cache_hit_ratio,
    tup_returned AS rows_returned,
    tup_fetched AS rows_fetched,
    tup_inserted AS rows_inserted,
    tup_updated AS rows_updated,
    tup_deleted AS rows_deleted
FROM pg_stat_database
WHERE datname = 'way2news';
```

### Slow Query Logging
```sql
-- Enable slow query logging
ALTER SYSTEM SET log_min_duration_statement = 1000; -- Log queries > 1s
ALTER SYSTEM SET log_statement = 'all'; -- Log all statements in dev
ALTER SYSTEM SET log_line_prefix = '%t [%p]: [%l-1] user=%u,db=%d,app=%a,client=%h';

-- Restart to apply
SELECT pg_reload_conf();
```

---

## 12. Data Retention Policy

### Retention Rules

| Data Type | Retention Period | Reason | Deletion Method |
|-----------|-----------------|--------|----------------|
| **User Accounts (Active)** | Indefinite | Service continuity | Soft delete |
| **User Accounts (Deleted)** | 90 days | Legal compliance | Anonymization |
| **Reading History** | 2 years | Analytics, personalization | Hard delete |
| **Analytics Events** | 90 days hot, 7 years cold | Business insights | Tiered storage |
| **Comments** | Indefinite | Public record | Soft delete |
| **Article Archives** | Indefinite | Historical record | None |
| **Logs** | 90 days | Security, debugging | Hard delete |
| **Audit Trails** | 7 years | Compliance, legal | Archive to cold storage |

### Data Archival Strategy
```sql
-- Archive old reading history to cold storage
INSERT INTO reading_history_archive
SELECT * FROM reading_history
WHERE started_at < NOW() - INTERVAL '90 days';

DELETE FROM reading_history
WHERE started_at < NOW() - INTERVAL '90 days';

-- Compress and move to S3
SELECT compress_chunk(i)
FROM show_chunks('reading_history') i
WHERE i < 'reading_history_90days_ago';
```

---

## Conclusion

This database design document provides a comprehensive blueprint for the Way2News data layer. The polyglot persistence approach ensures optimal performance for each use case, while the robust indexing, partitioning, and optimization strategies guarantee the platform can scale to millions of users.

Every design decision prioritizes data integrity, query performance, and operational excellence. The detailed schema specifications, migration strategies, and monitoring guidelines provide implementation-ready guidance for the engineering team.

---

*Document Approved by Database Architecture Team*

_________________________
Senior Database Architect, Way2News

_________________________
CTO, Way2News

_________________________
Principal Software Architect, Way2News