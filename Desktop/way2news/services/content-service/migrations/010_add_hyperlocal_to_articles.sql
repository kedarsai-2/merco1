-- Attach hyperlocal depth to articles so the feed can filter below district.
-- Nullable: existing district-level articles keep working unchanged.

ALTER TABLE articles ADD COLUMN IF NOT EXISTS mandal_id UUID REFERENCES mandals(id) ON DELETE SET NULL;
ALTER TABLE articles ADD COLUMN IF NOT EXISTS locality_id UUID REFERENCES localities(id) ON DELETE SET NULL;

CREATE INDEX IF NOT EXISTS idx_articles_mandal_id ON articles(mandal_id) WHERE mandal_id IS NOT NULL;
CREATE INDEX IF NOT EXISTS idx_articles_locality_id ON articles(locality_id) WHERE locality_id IS NOT NULL;
