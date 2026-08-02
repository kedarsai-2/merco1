-- Digital magazine editions: curated, dated collections of existing articles.

CREATE EXTENSION IF NOT EXISTS pgcrypto;

CREATE TABLE IF NOT EXISTS magazine_editions (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  magazine_slug VARCHAR(100) NOT NULL,
  title VARCHAR(300) NOT NULL,
  edition_date DATE NOT NULL,
  cover_image_url VARCHAR(1000),
  summary TEXT,
  language VARCHAR(10) NOT NULL DEFAULT 'te',
  is_published BOOLEAN NOT NULL DEFAULT FALSE,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  UNIQUE (magazine_slug, edition_date, language)
);

CREATE INDEX IF NOT EXISTS idx_magazine_editions_slug_date
  ON magazine_editions(magazine_slug, edition_date DESC);

CREATE TABLE IF NOT EXISTS magazine_articles (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  edition_id UUID NOT NULL REFERENCES magazine_editions(id) ON DELETE CASCADE,
  article_id UUID NOT NULL REFERENCES articles(id) ON DELETE CASCADE,
  page_number INTEGER NOT NULL DEFAULT 1,
  sort_order INTEGER NOT NULL DEFAULT 0,
  UNIQUE (edition_id, article_id)
);

CREATE INDEX IF NOT EXISTS idx_magazine_articles_edition
  ON magazine_articles(edition_id, sort_order);
