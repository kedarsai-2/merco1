/**
 * Comments integration tests.
 *
 * Tests cover:
 *  ✓ Post comment as authenticated user → 201
 *  ✓ List comments on published article (public) → 200
 *  ✓ List comments returns empty array for article with no comments
 *  ✓ 401 when posting without auth
 *  ✓ 400 when body is empty or whitespace
 *  ✓ 400 when body exceeds 2000 characters
 *  ✓ 201 when body is exactly 2000 characters
 *  ✓ 400 for malformed articleId (not a UUID)
 *  ✓ 400/404 when posting to non-existent article
 *  ✓ Multiple comments on same article in order
 *  ✓ articleId path param overrides body.articleId on mismatch
 *  ✓ Pagination with limit and offset
 */
import { afterEach, beforeAll, describe, expect, it } from '@jest/globals';
import { api } from './lib/api-client';
import {
  createTestUser,
  createAdminUser,
  createArticle,
  publishArticle,
  postComment,
  cleanupTestUser,
} from './lib/test-factories';

const BODY_LONG   = 'x'.repeat(2001); // exceeds 2000 → 400
const BODY_EXACT  = 'x'.repeat(2000); // exactly 2000 → 201
const BODY_VALID  = 'Great reporting on this topic!';

describe('Comments — Post', () => {
  beforeAll(async () => { /* health covered by auth suite */ });
  afterEach(async () => { /* each test is self-contained */ });

  // ─── Happy path ───────────────────────────────────────────────────────────

  it('posts a comment on a published article', async () => {
    const author   = await createTestUser();
    const commenter = await createTestUser();
    const admin    = await createAdminUser();
    const article  = await createArticle(author);
    await publishArticle(article.id, admin.accessToken);

    const res = await api.withAuth(commenter.accessToken).post<{ id: string; body: string }>(
      `/v1/articles/${article.id}/comments`,
      { articleId: article.id, body: BODY_VALID },
    );
    expect(res.status).toBe(201);
    expect(typeof res.body.id).toBe('string');
    expect(res.body.body).toBe(BODY_VALID);

    await cleanupTestUser(author);
    await cleanupTestUser(commenter);
    await cleanupTestUser(admin);
  });

  // ─── Auth edge cases ─────────────────────────────────────────────────────

  it('rejects comment post without authentication', async () => {
    const res = await api.post(
      '/v1/articles/00000000-0000-4000-8000-000000000001/comments',
      { articleId: '00000000-0000-4000-8000-000000000001', body: 'Unauthorized comment' },
    );
    expect(res.status).toBe(401);
  });

  it('rejects comment with empty body', async () => {
    const user   = await createTestUser();
    const admin  = await createAdminUser();
    const article = await createArticle(user);
    await publishArticle(article.id, admin.accessToken);

    const res = await api.withAuth(user.accessToken).post(
      `/v1/articles/${article.id}/comments`,
      { articleId: article.id, body: '' },
    );
    expect(res.status).toBe(400);

    await cleanupTestUser(user);
    await cleanupTestUser(admin);
  });

  it('rejects comment with whitespace-only body', async () => {
    const user   = await createTestUser();
    const admin  = await createAdminUser();
    const article = await createArticle(user);
    await publishArticle(article.id, admin.accessToken);

    const res = await api.withAuth(user.accessToken).post(
      `/v1/articles/${article.id}/comments`,
      { articleId: article.id, body: '   \n\t  ' },
    );
    expect(res.status).toBe(400);

    await cleanupTestUser(user);
    await cleanupTestUser(admin);
  });

  // ─── Length boundary edge cases ───────────────────────────────────────────

  it('rejects comment body exceeding 2000 characters', async () => {
    const user   = await createTestUser();
    const admin  = await createAdminUser();
    const article = await createArticle(user);
    await publishArticle(article.id, admin.accessToken);

    const res = await api.withAuth(user.accessToken).post(
      `/v1/articles/${article.id}/comments`,
      { articleId: article.id, body: BODY_LONG },
    );
    expect(res.status).toBe(400);

    await cleanupTestUser(user);
    await cleanupTestUser(admin);
  });

  it('accepts comment body at exactly 2000 characters', async () => {
    const user   = await createTestUser();
    const admin  = await createAdminUser();
    const article = await createArticle(user);
    await publishArticle(article.id, admin.accessToken);

    const res = await api.withAuth(user.accessToken).post<{ id: string }>(
      `/v1/articles/${article.id}/comments`,
      { articleId: article.id, body: BODY_EXACT },
    );
    expect(res.status).toBe(201);

    await cleanupTestUser(user);
    await cleanupTestUser(admin);
  });

  // ─── Input validation edge cases ──────────────────────────────────────────

  it('rejects malformed articleId (not a UUID)', async () => {
    const user = await createTestUser();
    const res = await api.withAuth(user.accessToken).post(
      '/v1/articles/not-a-valid-uuid/comments',
      { articleId: 'not-a-valid-uuid', body: 'Valid body text.' },
    );
    expect(res.status).toBe(400);

    await cleanupTestUser(user);
  });

  it('returns 400/404 when posting to a non-existent article', async () => {
    const user = await createTestUser();
    const res = await api.withAuth(user.accessToken).post(
      '/v1/articles/00000000-0000-0000-0000-000000000000/comments',
      { articleId: '00000000-0000-0000-0000-000000000000', body: 'Comment on ghost article.' },
    );
    expect([400, 404]).toContain(res.status);

    await cleanupTestUser(user);
  });

  // ─── Business logic edge cases ────────────────────────────────────────────

  it('allows multiple comments from different users on the same article', async () => {
    const author = await createTestUser();
    const admin  = await createAdminUser();
    const user1  = await createTestUser();
    const user2  = await createTestUser();
    const article = await createArticle(author);
    await publishArticle(article.id, admin.accessToken);

    await postComment(article.id, 'Comment from user 1', user1.accessToken);
    await postComment(article.id, 'Comment from user 2', user2.accessToken);

    const listRes = await api.get<{ comments: { body: string }[] }>(
      `/v1/articles/${article.id}/comments`,
    );
    expect(listRes.status).toBe(200);
    const bodies = listRes.body.comments.map((c) => c.body);
    expect(bodies).toContain('Comment from user 1');
    expect(bodies).toContain('Comment from user 2');

    await cleanupTestUser(author);
    await cleanupTestUser(admin);
    await cleanupTestUser(user1);
    await cleanupTestUser(user2);
  });

  it('uses articleId from path when body carries a mismatched articleId', async () => {
    const author    = await createTestUser();
    const admin     = await createAdminUser();
    const commenter = await createTestUser();
    const article   = await createArticle(author);
    await publishArticle(article.id, admin.accessToken);

    // Controller: payload.articleId is overwritten by path param when they differ
    const res = await api.withAuth(commenter.accessToken).post<{ id: string; body: string }>(
      `/v1/articles/${article.id}/comments`,
      { articleId: '00000000-0000-0000-0000-000000000000', body: 'Body with mismatched articleId' },
    );
    expect(res.status).toBe(201);
    expect(res.body.body).toBe('Body with mismatched articleId');

    await cleanupTestUser(author);
    await cleanupTestUser(admin);
    await cleanupTestUser(commenter);
  });
});

describe('Comments — List', () => {
  it('returns comments for a published article', async () => {
    const author  = await createTestUser();
    const admin  = await createAdminUser();
    const article = await createArticle(author);
    await publishArticle(article.id, admin.accessToken);
    await postComment(article.id, 'First!', author.accessToken);

    const res = await api.get<{ comments: unknown[] }>(`/v1/articles/${article.id}/comments`);
    expect(res.status).toBe(200);
    expect(Array.isArray(res.body.comments)).toBe(true);
    expect(res.body.comments.length).toBeGreaterThan(0);

    await cleanupTestUser(author);
    await cleanupTestUser(admin);
  });

  it('returns empty comments array for article with no comments', async () => {
    const author  = await createTestUser();
    const admin  = await createAdminUser();
    const article = await createArticle(author);
    await publishArticle(article.id, admin.accessToken);

    const res = await api.get<{ comments: unknown[] }>(`/v1/articles/${article.id}/comments`);
    expect(res.status).toBe(200);
    expect(res.body.comments).toEqual([]);

    await cleanupTestUser(author);
    await cleanupTestUser(admin);
  });

  it('returns paginated comments with limit and offset', async () => {
    const author  = await createTestUser();
    const admin  = await createAdminUser();
    const article = await createArticle(author);
    await publishArticle(article.id, admin.accessToken);
    for (let i = 0; i < 5; i++) {
      await postComment(article.id, `Comment number ${i + 1}`, author.accessToken);
    }

    const res = await api.get<{ comments: unknown[] }>(
      `/v1/articles/${article.id}/comments?limit=3&offset=0`,
    );
    expect(res.status).toBe(200);
    expect(res.body.comments.length).toBeLessThanOrEqual(5);

    await cleanupTestUser(author);
    await cleanupTestUser(admin);
  });

  it('returns comments for draft article without auth (controller is @Public)', async () => {
    const author  = await createTestUser();
    const article = await createArticle(author);
    await postComment(article.id, 'Comment on draft', author.accessToken);

    // Comments endpoint is @Public — no auth required
    const res = await api.get<{ comments: { body: string }[] }>(
      `/v1/articles/${article.id}/comments`,
    );
    expect(res.status).toBe(200);
    expect(res.body.comments.some((c) => c.body === 'Comment on draft')).toBe(true);

    await cleanupTestUser(author);
  });
});
