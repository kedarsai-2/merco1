-- Add covering indexes that the content-service media module uses.
-- The main lookup paths are: status='ready' for serving, article_id for
-- embedding in stories, and type='image' for image-only endpoints.

CREATE INDEX IF NOT EXISTS idx_media_assets_status_created
ON media_assets(status, created_at DESC);

CREATE INDEX IF NOT EXISTS idx_media_assets_article_id
ON media_assets(article_id);

CREATE INDEX IF NOT EXISTS idx_media_assets_type
ON media_assets(type) WHERE status = 'ready';