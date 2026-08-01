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