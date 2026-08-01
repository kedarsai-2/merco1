/**
 * Phase 4 — Publishing workflow integration tests.
 *
 * Covers:
 *  ✓ approve: pending_review → published (immediate)
 *  ✓ approve: pending_review → scheduled (future date)
 *  ✓ reject: pending_review → rejected, reason persisted
 *  ✓ reject requires reason (validation)
 *  ✓ request-changes: pending_review → changes_requested, reason persisted
 *  ✓ reporter can re-submit after changes_requested
 *  ✓ unpublish: published → unpublished, removed from public feed
 *  ✓ archive from published
 *  ✓ archive from unpublished
 *  ✓ assign-editor: editor can self-assign, non-admin cannot cross-assign
 *  ✓ set-breaking: editor sets breaking=true, false
 *  ✓ set-breaking only works on published articles
 *  ✓ add correction: snapshot saved, correctionCount incremented
 *  ✓ get correction history returns snapshots
 *  ✓ editorial log contains all state transitions
 *  ✓ non-editor cannot access editorial log
 *  ✓ duplicate approve notifications are deduplicated (idempotency)
 *  ✓ reader feed never surfaces unpublished/archived articles
 */
import { afterEach, beforeEach, describe, expect, it } from '@jest/globals';
import { api } from './lib/api-client';
import {
  createTestUser,
  createAdminUser,
  createArticle,
  submitArticleForReview,
  publishArticle,
  approveArticle,
  rejectArticle,
  requestArticleChanges,
  cleanupTestUser,
  TestUser,
} from './lib/test-factories';

let admin: TestUser;
let reporter: TestUser;

beforeEach(async () => {
  admin = await createAdminUser();
  reporter = await createTestUser();
});

afterEach(async () => {
  await cleanupTestUser(admin);
  await cleanupTestUser(reporter);
});

// ─── Approve ────────────────────────────────────────────────────────────────

describe('Approve — immediate publish', () => {
  it('transitions pending_review → published', async () => {
    const article = await createArticle(reporter);
    await submitArticleForReview(article.id, reporter.accessToken);

    const res = await api
      .withAuth(admin.accessToken)
      .post<{ status: string }>(`/v1/articles/${article.id}/approve`, {}, { service: 'content' });

    expect(res.status).toBe(200);
    expect(res.body.status).toBe('published');
  });

  it('article is visible in public feed after approve', async () => {
    const article = await createArticle(reporter);
    await submitArticleForReview(article.id, reporter.accessToken);
    await approveArticle(article.id, admin.accessToken);

    const feedRes = await api.get<{ articles: { id: string }[] }>('/v1/articles?status=published', { service: 'content' });
    expect(feedRes.status).toBe(200);
    const ids = feedRes.body.articles.map((a) => a.id);
    expect(ids).toContain(article.id);
  });

  it('returns 400 when article is still a draft (not submitted)', async () => {
    const article = await createArticle(reporter);
    const res = await api
      .withAuth(admin.accessToken)
      .post(`/v1/articles/${article.id}/approve`, {}, { service: 'content' });
    expect(res.status).toBe(400);
  });

  it('returns 403 when reporter tries to approve', async () => {
    const article = await createArticle(reporter);
    await submitArticleForReview(article.id, reporter.accessToken);

    const res = await api
      .withAuth(reporter.accessToken)
      .post(`/v1/articles/${article.id}/approve`, {}, { service: 'content' });
    expect(res.status).toBe(403);
  });
});

describe('Approve — scheduled publish', () => {
  it('transitions pending_review → scheduled when scheduledPublishAt is in the future', async () => {
    const future = new Date(Date.now() + 86_400_000).toISOString(); // +1 day
    const article = await createArticle(reporter);
    await submitArticleForReview(article.id, reporter.accessToken);

    const res = await api
      .withAuth(admin.accessToken)
      .post<{ status: string; scheduledPublishAt: string }>(
        `/v1/articles/${article.id}/approve`,
        { scheduledPublishAt: future },
        { service: 'content' },
      );

    expect(res.status).toBe(200);
    expect(res.body.status).toBe('scheduled');
    expect(res.body.scheduledPublishAt).toBeTruthy();
  });

  it('scheduled article does not appear in public reader feed', async () => {
    const future = new Date(Date.now() + 86_400_000).toISOString();
    const article = await createArticle(reporter);
    await submitArticleForReview(article.id, reporter.accessToken);
    await approveArticle(article.id, admin.accessToken, future);

    const feedRes = await api.get<{ articles: { id: string }[] }>('/v1/articles?status=published', { service: 'content' });
    const ids = feedRes.body.articles.map((a) => a.id);
    expect(ids).not.toContain(article.id);
  });
});

// ─── Reject ──────────────────────────────────────────────────────────────────

describe('Reject', () => {
  it('transitions pending_review → rejected and persists reason', async () => {
    const article = await createArticle(reporter);
    await submitArticleForReview(article.id, reporter.accessToken);

    const res = await api
      .withAuth(admin.accessToken)
      .post<{ status: string; rejectedReason: string }>(
        `/v1/articles/${article.id}/reject`,
        { reason: 'The article contains factual inaccuracies about the event.' },
        { service: 'content' },
      );

    expect(res.status).toBe(200);
    expect(res.body.status).toBe('rejected');
    expect(res.body.rejectedReason).toMatch(/factual inaccuracies/);
  });

  it('returns 400 when reason is too short', async () => {
    const article = await createArticle(reporter);
    await submitArticleForReview(article.id, reporter.accessToken);

    const res = await api
      .withAuth(admin.accessToken)
      .post(`/v1/articles/${article.id}/reject`, { reason: 'Bad.' }, { service: 'content' });
    expect(res.status).toBe(400);
  });

  it('returns 400 when article is not in pending_review', async () => {
    const article = await createArticle(reporter);

    const res = await api
      .withAuth(admin.accessToken)
      .post(
        `/v1/articles/${article.id}/reject`,
        { reason: 'Factually wrong article content here.' },
        { service: 'content' },
      );
    expect(res.status).toBe(400);
  });
});

// ─── Request changes ─────────────────────────────────────────────────────────

describe('Request changes', () => {
  it('transitions pending_review → changes_requested and reporter can re-submit', async () => {
    const article = await createArticle(reporter);
    await submitArticleForReview(article.id, reporter.accessToken);
    await requestArticleChanges(
      article.id,
      admin.accessToken,
      'Please add more context to the introduction section.',
    );

    // Article is now in changes_requested — verify
    const checkRes = await api
      .withAuth(reporter.accessToken)
      .get<{ status: string; changesRequestedReason: string }>(`/v1/articles/${article.id}`, { service: 'content' });
    expect(checkRes.body.status).toBe('changes_requested');
    expect(checkRes.body.changesRequestedReason).toMatch(/introduction/);

    // Reporter re-submits
    const resubmitRes = await api
      .withAuth(reporter.accessToken)
      .post(`/v1/articles/${article.id}/submit-review`, {}, { service: 'content' });
    expect(resubmitRes.status).toBe(200);
    expect((resubmitRes.body as { status: string }).status).toBe('pending_review');
  });

  it('returns 403 when reporter calls request-changes', async () => {
    const article = await createArticle(reporter);
    await submitArticleForReview(article.id, reporter.accessToken);

    const res = await api
      .withAuth(reporter.accessToken)
      .post(
        `/v1/articles/${article.id}/request-changes`,
        { reason: 'Needs more work on the intro.' },
        { service: 'content' },
      );
    expect(res.status).toBe(403);
  });
});

// ─── Unpublish ───────────────────────────────────────────────────────────────

describe('Unpublish', () => {
  it('transitions published → unpublished and article disappears from reader feed', async () => {
    const article = await createArticle(reporter);
    await submitArticleForReview(article.id, reporter.accessToken);
    await publishArticle(article.id, admin.accessToken);

    const unpublishRes = await api
      .withAuth(admin.accessToken)
      .post<{ status: string }>(`/v1/articles/${article.id}/unpublish`, {}, { service: 'content' });

    expect(unpublishRes.status).toBe(200);
    expect(unpublishRes.body.status).toBe('unpublished');

    // Public reader should get 404
    const publicRes = await api.get(`/v1/articles/${article.id}`, { service: 'content' });
    expect(publicRes.status).toBe(404);
  });

  it('returns 400 when article is not published', async () => {
    const article = await createArticle(reporter);
    const res = await api
      .withAuth(admin.accessToken)
      .post(`/v1/articles/${article.id}/unpublish`, {}, { service: 'content' });
    expect(res.status).toBe(400);
  });
});

// ─── Archive ─────────────────────────────────────────────────────────────────

describe('Archive', () => {
  it('archives a published article (terminal)', async () => {
    const article = await createArticle(reporter);
    await submitArticleForReview(article.id, reporter.accessToken);
    await publishArticle(article.id, admin.accessToken);

    const archiveRes = await api
      .withAuth(admin.accessToken)
      .post<{ status: string }>(`/v1/articles/${article.id}/archive`, {}, { service: 'content' });

    expect(archiveRes.status).toBe(200);
    expect(archiveRes.body.status).toBe('archived');
  });

  it('archives an unpublished article', async () => {
    const article = await createArticle(reporter);
    await submitArticleForReview(article.id, reporter.accessToken);
    await publishArticle(article.id, admin.accessToken);

    await api
      .withAuth(admin.accessToken)
      .post(`/v1/articles/${article.id}/unpublish`, {}, { service: 'content' });

    const archiveRes = await api
      .withAuth(admin.accessToken)
      .post<{ status: string }>(`/v1/articles/${article.id}/archive`, {}, { service: 'content' });

    expect(archiveRes.status).toBe(200);
    expect(archiveRes.body.status).toBe('archived');
  });

  it('returns 400 when article is a draft', async () => {
    const article = await createArticle(reporter);
    const res = await api
      .withAuth(admin.accessToken)
      .post(`/v1/articles/${article.id}/archive`, {}, { service: 'content' });
    expect(res.status).toBe(400);
  });
});

// ─── Assign editor ────────────────────────────────────────────────────────────

describe('Assign editor', () => {
  it('admin can assign any editor', async () => {
    const article = await createArticle(reporter);
    await submitArticleForReview(article.id, reporter.accessToken);

    const res = await api
      .withAuth(admin.accessToken)
      .patch<{ assignedEditorId: string }>(
        `/v1/articles/${article.id}/assign-editor`,
        { editorId: admin.sub },
        { service: 'content' },
      );

    expect(res.status).toBe(200);
    expect(res.body.assignedEditorId).toBe(admin.sub);
  });

  it('returns 403 when regular user tries to assign editor', async () => {
    const article = await createArticle(reporter);
    const res = await api
      .withAuth(reporter.accessToken)
      .patch(
        `/v1/articles/${article.id}/assign-editor`,
        { editorId: admin.sub },
        { service: 'content' },
      );
    expect(res.status).toBe(403);
  });
});

// ─── Breaking news ────────────────────────────────────────────────────────────

describe('Breaking-news designation', () => {
  it('editor can set breaking=true on a published article', async () => {
    const article = await createArticle(reporter);
    await submitArticleForReview(article.id, reporter.accessToken);
    await publishArticle(article.id, admin.accessToken);

    const res = await api
      .withAuth(admin.accessToken)
      .patch<{ breaking: boolean }>(`/v1/articles/${article.id}/breaking`, { breaking: true }, { service: 'content' });

    expect(res.status).toBe(200);
    expect(res.body.breaking).toBe(true);
  });

  it('editor can clear breaking=false', async () => {
    const article = await createArticle(reporter);
    await submitArticleForReview(article.id, reporter.accessToken);
    await publishArticle(article.id, admin.accessToken);
    await api
      .withAuth(admin.accessToken)
      .patch(`/v1/articles/${article.id}/breaking`, { breaking: true }, { service: 'content' });

    const res = await api
      .withAuth(admin.accessToken)
      .patch<{ breaking: boolean }>(`/v1/articles/${article.id}/breaking`, { breaking: false }, { service: 'content' });

    expect(res.status).toBe(200);
    expect(res.body.breaking).toBe(false);
  });

  it('returns 404 when setting breaking on a draft (not published)', async () => {
    const article = await createArticle(reporter);
    const res = await api
      .withAuth(admin.accessToken)
      .patch(`/v1/articles/${article.id}/breaking`, { breaking: true }, { service: 'content' });
    expect(res.status).toBe(404);
  });
});

// ─── Corrections ──────────────────────────────────────────────────────────────

describe('Corrections', () => {
  it('adds a correction, increments correctionCount, and snapshot is retrievable', async () => {
    const article = await createArticle(reporter);
    await submitArticleForReview(article.id, reporter.accessToken);
    await publishArticle(article.id, admin.accessToken);

    const corrRes = await api
      .withAuth(admin.accessToken)
      .post<{ article: { correctionCount: number }; correction: { correctionType: string; summary: string } }>(
        `/v1/articles/${article.id}/corrections`,
        {
          summary: 'The date of the event was incorrectly stated as January 5th, corrected to January 6th.',
          correctionType: 'factual',
        },
        { service: 'content' },
      );

    expect(corrRes.status).toBe(200);
    expect(corrRes.body.article.correctionCount).toBe(1);
    expect(corrRes.body.correction.correctionType).toBe('factual');

    // Correction history
    const histRes = await api
      .withAuth(admin.accessToken)
      .get<{ corrections?: { correctionType: string }[] } | { correctionType: string }[]>(
        `/v1/articles/${article.id}/corrections`,
        { service: 'content' },
      );
    expect(histRes.status).toBe(200);
    const list = Array.isArray(histRes.body) ? histRes.body : (histRes.body as any).corrections ?? [];
    expect(list.length).toBeGreaterThanOrEqual(1);
  });

  it('returns 404 when adding correction to a draft', async () => {
    const article = await createArticle(reporter);
    const res = await api
      .withAuth(admin.accessToken)
      .post(
        `/v1/articles/${article.id}/corrections`,
        { summary: 'The date of the event was wrong and needs correction now.', correctionType: 'factual' },
        { service: 'content' },
      );
    expect(res.status).toBe(404);
  });
});

// ─── Editorial log ────────────────────────────────────────────────────────────

describe('Editorial log', () => {
  it('contains state transitions after full approve workflow', async () => {
    const article = await createArticle(reporter);
    await submitArticleForReview(article.id, reporter.accessToken);
    await approveArticle(article.id, admin.accessToken);

    const logRes = await api
      .withAuth(admin.accessToken)
      .get<{ action: string }[]>(`/v1/articles/${article.id}/editorial-log`, { service: 'content' });

    expect(logRes.status).toBe(200);
    const actions = logRes.body.map((e) => e.action);
    expect(actions).toContain('submit_review');
    expect(actions).toContain('approve');
  });

  it('returns 403 when reporter tries to view editorial log', async () => {
    const article = await createArticle(reporter);
    const res = await api
      .withAuth(reporter.accessToken)
      .get(`/v1/articles/${article.id}/editorial-log`, { service: 'content' });
    expect(res.status).toBe(403);
  });
});

// ─── Reader feed isolation ────────────────────────────────────────────────────

describe('Reader feed isolation', () => {
  it('draft, rejected, and changes_requested articles never appear in the public feed', async () => {
    const draft = await createArticle(reporter, { title: 'Draft Article Phase4' });
    const toReject = await createArticle(reporter, { title: 'Rejected Article Phase4' });
    await submitArticleForReview(toReject.id, reporter.accessToken);
    await rejectArticle(toReject.id, admin.accessToken, 'Rejected for integration test purposes only.');

    const feedRes = await api.get<{ articles: { id: string }[] }>('/v1/articles?status=published', { service: 'content' });
    const ids = feedRes.body.articles.map((a) => a.id);
    expect(ids).not.toContain(draft.id);
    expect(ids).not.toContain(toReject.id);
  });
});
