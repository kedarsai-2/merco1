-- Polls: question + options with opening/closing time and lifecycle status,
-- backed by an authoritative vote ledger (poll_votes) rather than a
-- client-supplied or denormalized counter.
CREATE TABLE IF NOT EXISTS polls (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    article_id UUID REFERENCES articles(id),
    category VARCHAR(100),
    question VARCHAR(500) NOT NULL,
    status VARCHAR(20) NOT NULL DEFAULT 'draft', -- draft | active | closed
    opens_at TIMESTAMPTZ,
    closes_at TIMESTAMPTZ,
    created_by UUID,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    CONSTRAINT chk_polls_status CHECK (status IN ('draft', 'active', 'closed')),
    CONSTRAINT chk_polls_window CHECK (
        opens_at IS NULL OR closes_at IS NULL OR opens_at < closes_at
    )
);

CREATE TABLE IF NOT EXISTS poll_options (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    poll_id UUID NOT NULL REFERENCES polls(id) ON DELETE CASCADE,
    text VARCHAR(280) NOT NULL,
    sort_order INTEGER NOT NULL DEFAULT 0,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- One row per (poll, user): the unique constraint is what makes voting
-- idempotent and race-safe under concurrent submissions — Postgres, not
-- application code, is the thing that guarantees only one vote per user
-- ever exists for a given poll.
CREATE TABLE IF NOT EXISTS poll_votes (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    poll_id UUID NOT NULL REFERENCES polls(id) ON DELETE CASCADE,
    option_id UUID NOT NULL REFERENCES poll_options(id) ON DELETE CASCADE,
    user_id UUID NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    CONSTRAINT uq_poll_votes_poll_user UNIQUE (poll_id, user_id)
);

CREATE INDEX IF NOT EXISTS idx_polls_article_id ON polls(article_id);
CREATE INDEX IF NOT EXISTS idx_polls_status ON polls(status, closes_at);
CREATE INDEX IF NOT EXISTS idx_poll_options_poll_id ON poll_options(poll_id, sort_order);
CREATE INDEX IF NOT EXISTS idx_poll_votes_poll_id ON poll_votes(poll_id);
CREATE INDEX IF NOT EXISTS idx_poll_votes_option_id ON poll_votes(option_id);
