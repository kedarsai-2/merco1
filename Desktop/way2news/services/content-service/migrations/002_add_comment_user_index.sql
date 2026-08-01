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