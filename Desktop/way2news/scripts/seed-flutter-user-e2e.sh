#!/usr/bin/env bash
# Seed published articles for Flutter User Docker E2E and local UX demos.
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
COMPOSE=(docker compose -f "$ROOT/docker-compose.prod.yml")

"${COMPOSE[@]}" exec -T postgres psql -U postgres -d way2news <<'SQL'
INSERT INTO articles (
  id, title, slug, excerpt, content,
  author_id, publisher_id, region_id, category_id,
  status, featured, breaking, published_at,
  likes_count, comments_count
) VALUES
(
  'aaaaaaaa-1111-4111-8111-111111111111',
  'State cabinet approves irrigation package for drought-hit districts',
  'irrigation-package-integration-test',
  'The package targets districts with delayed monsoon.',
  'The state cabinet on Tuesday cleared a special irrigation package aimed at districts that received deficient rainfall this season. Officials said the first phase will restore canal networks and provide drip-irrigation subsidies to small farmers. Water resources minister said tenders would be floated within 30 days. Farmers associations welcomed the move but demanded faster disbursement at the village level. This content is long enough for integration testing of story detail rendering.',
  'bbbbbbbb-1111-4111-8111-111111111111',
  'cccccccc-1111-4111-8111-111111111111',
  'dddddddd-1111-4111-8111-111111111111',
  'eeeeeeee-1111-4111-8111-111111111111',
  'published', true, true, NOW() - interval '2 hours', 128, 34
),
(
  'aaaaaaaa-2222-4222-8222-222222222222',
  'Hyderabad metro Phase 2 tunnels breakthrough celebrated',
  'hyderabad-metro-phase2-integration',
  'Engineers mark a milestone on Corridor 2 of the metro expansion.',
  'City leaders gathered near Raidurg as metro Phase 2 tunnel boring machines completed a key breakthrough on Corridor 2. Officials said track laying would start next month and trial runs could begin within a year. Commuters hope the expansion will ease peak-hour congestion between IT hubs and the Old City. The project includes accessibility upgrades at every new station. This content is long enough for integration testing of story detail rendering and search.',
  'bbbbbbbb-2222-4222-8222-222222222222',
  'cccccccc-2222-4222-8222-222222222222',
  'dddddddd-2222-4222-8222-222222222222',
  'eeeeeeee-2222-4222-8222-222222222222',
  'published', true, false, NOW() - interval '5 hours', 89, 12
),
(
  'aaaaaaaa-3333-4333-8333-333333333333',
  'Startup accelerator opens applications for health-tech founders',
  'health-tech-accelerator-integration',
  'A new cohort will fund early-stage teams building for rural clinics.',
  'A statewide startup accelerator today opened applications for health-tech founders building tools for rural primary care. Selected teams will receive mentoring, cloud credits, and introductions to district hospitals. Organizers said telemedicine, diagnostics logistics, and medical inventory tracking are priority themes. Applications close in six weeks with demo day planned for the autumn. This content is long enough for integration testing of story detail rendering and bookmarks.',
  'bbbbbbbb-3333-4333-8333-333333333333',
  'cccccccc-3333-4333-8333-333333333333',
  'dddddddd-3333-4333-8333-333333333333',
  'eeeeeeee-3333-4333-8333-333333333333',
  'published', false, false, NOW() - interval '8 hours', 56, 8
),
(
  'aaaaaaaa-4444-4444-8444-444444444444',
  'Domestic cricketer hits unbeaten 186 as Ranji quarter-final goes to final day',
  'ranji-quarterfinal-century-demo',
  'A marathon innings kept the hosts alive after early collapses on a turning track.',
  'An unbeaten 186 from the home side''s number five reshaped the Ranji Trophy quarter-final on day four, as the visitors faced a daunting fourth-innings chase. Bowling coach credited improved footwork against spin, while the opposing captain called the pitch challenging but fair. Crowds packed the pavilion as the match headed into a tense final day.',
  'bbbbbbbb-4444-4444-8444-444444444444',
  'cccccccc-4444-4444-8444-444444444444',
  'dddddddd-4444-4444-8444-444444444444',
  'eeeeeeee-4444-4444-8444-444444444444',
  'published', false, false, NOW() - interval '11 hours', 89, 12
),
(
  'aaaaaaaa-5555-4555-8555-555555555555',
  'Wholesale prices ease for third week as vegetable arrivals pick up',
  'wholesale-prices-vegetables-ease-demo',
  'Tomato and onion arrivals improved supply at major mandis, traders report.',
  'Wholesale vegetable prices softened for a third consecutive week as arrivals improved across major agricultural markets. Traders attributed the correction to better transport links and moderate demand ahead of upcoming festivals. Retailers said consumers should see relief on staples within days if the trend holds.',
  'bbbbbbbb-5555-4555-8555-555555555555',
  'cccccccc-5555-4555-8555-555555555555',
  'dddddddd-5555-4555-8555-555555555555',
  'eeeeeeee-5555-4555-8555-555555555555',
  'published', false, false, NOW() - interval '14 hours', 41, 5
),
(
  'aaaaaaaa-6666-4666-8666-666666666666',
  'Film festival opens with tribute to folk musicians from coastal districts',
  'film-festival-folk-tribute-demo',
  'Opening night featured restored recordings and a live ensemble performance.',
  'The regional film festival opened with a tribute concert honoring folk musicians from coastal districts, featuring restored archival recordings and a live ensemble. Organizers announced grants for documentary projects on disappearing oral traditions. Festival passes sold out within hours of the opening announcement.',
  'bbbbbbbb-6666-4666-8666-666666666666',
  'cccccccc-6666-4666-8666-666666666666',
  'dddddddd-6666-4666-8666-666666666666',
  'eeeeeeee-6666-4666-8666-666666666666',
  'published', true, false, NOW() - interval '18 hours', 72, 19
),
(
  'aaaaaaaa-7777-4777-8777-777777777777',
  'Health department launches heatwave advisory for vulnerable populations',
  'heatwave-advisory-launch-demo',
  'Cooling centers and mobile hydration units will operate in high-risk wards.',
  'The health department issued a heatwave advisory activating cooling centers and mobile hydration units in high-risk urban wards. Officials urged schools and outdoor employers to adjust schedules during peak afternoon hours. Volunteers will distribute oral rehydration kits at transit hubs through the weekend.',
  'bbbbbbbb-7777-4777-8777-777777777777',
  'cccccccc-7777-4777-8777-777777777777',
  'dddddddd-7777-4777-8777-777777777777',
  'eeeeeeee-7777-4777-8777-777777777777',
  'published', false, false, NOW() - interval '22 hours', 33, 6
),
(
  'aaaaaaaa-8888-4888-8888-888888888888',
  'Opposition walks out over rural employment audit delays',
  'opposition-walkout-employment-audit-demo',
  'Legislators demanded a time-bound report on pending wage disbursements.',
  'Opposition members staged a walkout after the government declined to set a fixed deadline for completing audits of rural employment scheme wage disbursements. The rural development minister said verification was ongoing and accused the opposition of politicizing administrative delays. The speaker adjourned the house until tomorrow morning.',
  'bbbbbbbb-8888-4888-8888-888888888888',
  'cccccccc-8888-4888-8888-888888888888',
  'dddddddd-8888-4888-8888-888888888888',
  'eeeeeeee-8888-4888-8888-888888888888',
  'published', false, false, NOW() - interval '1 day', 64, 27
)
ON CONFLICT (id) DO UPDATE SET
  title = EXCLUDED.title,
  excerpt = EXCLUDED.excerpt,
  content = EXCLUDED.content,
  status = 'published',
  featured = EXCLUDED.featured,
  breaking = EXCLUDED.breaking,
  published_at = EXCLUDED.published_at,
  likes_count = EXCLUDED.likes_count,
  comments_count = EXCLUDED.comments_count,
  deleted_at = NULL;

INSERT INTO article_search_index(article_id, title_tsv, content_tsv)
SELECT id, to_tsvector('english', title), to_tsvector('english', content)
FROM articles
ON CONFLICT (article_id) DO UPDATE
SET title_tsv = EXCLUDED.title_tsv,
    content_tsv = EXCLUDED.content_tsv,
    indexed_at = NOW();
SQL

echo "Seeded 8 published demo articles for Flutter User."
