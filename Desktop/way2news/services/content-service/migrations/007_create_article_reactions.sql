-- Like/unlike reactions, one per user per article. articles.likes_count is
-- maintained by the application (see ReactionsRepository) rather than a
-- trigger, matching this codebase's existing raw-SQL-repository style.
CREATE TABLE IF NOT EXISTS article_reactions (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL,
  article_id UUID NOT NULL REFERENCES articles(id) ON DELETE CASCADE,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  UNIQUE (user_id, article_id)
);

CREATE INDEX IF NOT EXISTS idx_article_reactions_article_id
ON article_reactions(article_id);

CREATE INDEX IF NOT EXISTS idx_article_reactions_user_id
ON article_reactions(user_id, created_at DESC);
