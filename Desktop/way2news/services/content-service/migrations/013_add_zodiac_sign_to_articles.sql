-- Horoscope is delivered through the articles system: a `horoscope` category
-- plus a per-sign tag on the article. Nullable so all other content is unaffected.

ALTER TABLE articles ADD COLUMN IF NOT EXISTS zodiac_sign VARCHAR(20);

CREATE INDEX IF NOT EXISTS idx_articles_zodiac_sign
  ON articles(zodiac_sign) WHERE zodiac_sign IS NOT NULL;
