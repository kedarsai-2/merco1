-- DEV/DEMO SEED — not auto-run by MigrationService (lives under migrations/seeds,
-- which the runner does not scan). Apply manually against a local database to
-- populate the hyperlocal + new-vertical features with sample rows:
--   psql "$DATABASE_URL" -f services/content-service/migrations/seeds/dev_hyperlocal_and_verticals.sql
-- Safe to run repeatedly (ON CONFLICT / guarded inserts). Never run in production.

-- Ensure a horoscope and buzz category exist (idempotent by unique slug).
INSERT INTO categories (name, slug, sort_order, active)
VALUES
  ('Horoscope', 'horoscope', 90, TRUE),
  ('Buzz', 'buzz', 91, TRUE)
ON CONFLICT (slug) DO NOTHING;

-- Mandals + localities for the first available district (region).
DO $$
DECLARE
  d_id UUID;
  m_id UUID;
BEGIN
  SELECT id INTO d_id FROM regions WHERE active = TRUE ORDER BY created_at LIMIT 1;
  IF d_id IS NULL THEN
    RAISE NOTICE 'No regions found — seed regions first; skipping hyperlocal seed.';
    RETURN;
  END IF;

  INSERT INTO mandals (name, name_te, district_id, state_province)
  VALUES
    ('Tenali', 'తెనాలి', d_id, 'Andhra Pradesh'),
    ('Bapatla', 'బాపట్ల', d_id, 'Andhra Pradesh'),
    ('Mangalagiri', 'మంగళగిరి', d_id, 'Andhra Pradesh')
  ON CONFLICT DO NOTHING;

  SELECT id INTO m_id FROM mandals WHERE district_id = d_id ORDER BY name LIMIT 1;
  IF m_id IS NOT NULL THEN
    INSERT INTO localities (name, name_te, mandal_id, district_id)
    VALUES
      ('Kolakaluru', 'కొలకలూరు', m_id, d_id),
      ('Angalakuduru', 'అంగలకుదురు', m_id, d_id)
    ON CONFLICT DO NOTHING;
  END IF;
END $$;

-- Sample jobs (deadlines in the future so they stay visible).
INSERT INTO jobs (title, organization, category, qualification, total_posts, apply_end_date, official_url, source_name)
VALUES
  ('Junior Assistant Recruitment', 'AP Public Service Commission', 'psc', 'Any Graduate', 320, CURRENT_DATE + INTERVAL '10 days', 'https://example.gov/psc-junior-assistant', 'APPSC'),
  ('Bank Clerk 2026', 'National Bank', 'bank_job', 'Graduate', 1500, CURRENT_DATE + INTERVAL '4 days', 'https://example.gov/bank-clerk', 'IBPS'),
  ('Railway Group D', 'Indian Railways', 'railway', '10th Pass', 5000, CURRENT_DATE + INTERVAL '2 days', 'https://example.gov/railway-group-d', 'RRB')
ON CONFLICT DO NOTHING;

-- Sample published magazine edition (business shelf).
INSERT INTO magazine_editions (magazine_slug, title, edition_date, summary, language, is_published)
VALUES ('business', 'Business Weekly', CURRENT_DATE, 'Markets, startups and policy this week.', 'te', TRUE)
ON CONFLICT (magazine_slug, edition_date, language) DO NOTHING;
