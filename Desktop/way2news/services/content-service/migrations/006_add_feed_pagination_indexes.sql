-- Backs the opaque keyset-pagination cursor added to ArticlesRepository.list
-- (WHERE status = ? ... ORDER BY created_at DESC, id DESC). The existing
-- idx_articles_status index only covers (status, published_at), which does
-- not accelerate this created_at/id ordering.
CREATE INDEX IF NOT EXISTS idx_articles_status_created_id
ON articles(status, created_at DESC, id DESC);
