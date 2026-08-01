-- "Not interested"/hide-article state, per authenticated user. Read
-- directly by feed-service (shared database — same convention already used
-- for its regions/categories joins) to exclude hidden articles from feeds.
CREATE TABLE IF NOT EXISTS hidden_articles (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  article_id UUID NOT NULL,
  reason VARCHAR(50),
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  UNIQUE (user_id, article_id)
);

CREATE INDEX IF NOT EXISTS idx_hidden_articles_user_id
ON hidden_articles(user_id, created_at DESC);
