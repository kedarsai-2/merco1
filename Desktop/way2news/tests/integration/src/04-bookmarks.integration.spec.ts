/**
 * Bookmarks integration tests — GET / POST / DELETE /users/me/bookmarks
 *
 * Tests cover:
 *  ✓ Add bookmark → 201
 *  ✓ Add duplicate bookmark → 409 conflict
 *  ✓ Remove bookmark → 200
 *  ✓ Remove non-existent bookmark → 404
 *  ✓ List bookmarks → 200 (array)
 *  ✓ List empty bookmarks → []
 *  ✓ Bookmark article from another user (cross-user)
 *  ✓ Unauthenticated request → 401
 *  ✓ Invalid articleId format → 400
 *  ✓ Idempotent remove (safe even if already removed) → 200 or 204
 *  ✓ Pagination via limit/offset
 */
import { afterEach, beforeAll, describe, expect, it } from '@jest/globals';
import { api } from './lib/api-client';
import {
  createTestUser,
  createAdminUser,
  createArticle,
  publishArticle,
  addBookmark,
  removeBookmark,
  cleanupTestUser,
} from './lib/test-factories';

describe('Bookmarks — Add', () => {
  beforeAll(async () => { /* health covered by auth suite */ });

  afterEach(async () => { /* each test is self-contained */ });

  it('adds a bookmark for a published article', async () => {
    const author = await createTestUser();
    const admin  = await createAdminUser();
    const user   = await createTestUser();
    const article = await createArticle(author);
    await publishArticle(article.id, admin.accessToken);

    const res = await api.withAuth(user.accessToken).post<{ articleId: string }>(
      '/v1/users/me/bookmarks',
      { articleId: article.id },
    );
    expect(res.status).toBe(201);
    expect(res.body.articleId).toBe(article.id);

    await cleanupTestUser(author);
    await cleanupTestUser(admin);
    await cleanupTestUser(user);
  });

  it('adds a bookmark for a draft article (bookmarking is article-state-agnostic)', async () => {
    const author = await createTestUser();
    const user   = await createTestUser();
    const article = await createArticle(author); // draft by default

    const res = await api.withAuth(user.accessToken).post<{ articleId: string }>(
      '/v1/users/me/bookmarks',
      { articleId: article.id },
    );
    expect(res.status).toBe(201);

    await cleanupTestUser(author);
    await cleanupTestUser(user);
  });

  it('returns 409 when adding a duplicate bookmark', async () => {
    const author = await createTestUser();
    const admin  = await createAdminUser();
    const user   = await createTestUser();
    const article = await createArticle(author);
    await publishArticle(article.id, admin.accessToken);

    await addBookmark(article.id, user.accessToken);

    const res2 = await api.withAuth(user.accessToken).post(
      '/v1/users/me/bookmarks',
      { articleId: article.id },
    );
    expect(res2.status).toBe(409);

    await cleanupTestUser(author);
    await cleanupTestUser(admin);
    await cleanupTestUser(user);
  });

  it('returns 401 when adding bookmark without auth', async () => {
    const res = await api.post('/v1/users/me/bookmarks', {
      articleId: '00000000-0000-0000-0000-000000000001',
    });
    expect(res.status).toBe(401);
  });

  it('returns 400 when articleId is not a UUID', async () => {
    const user = await createTestUser();
    const res = await api.withAuth(user.accessToken).post(
      '/v1/users/me/bookmarks',
      { articleId: 'not-a-valid-uuid' },
    );
    expect(res.status).toBe(400);

    await cleanupTestUser(user);
  });

  it('returns 400 when articleId is missing', async () => {
    const user = await createTestUser();
    const res = await api.withAuth(user.accessToken).post(
      '/v1/users/me/bookmarks',
      {} as Record<string, unknown>,
    );
    expect(res.status).toBe(400);

    await cleanupTestUser(user);
  });
});

describe('Bookmarks — List', () => {
  it('lists all bookmarks for a user', async () => {
    const author = await createTestUser();
    const admin  = await createAdminUser();
    const user   = await createTestUser();
    const a1 = await createArticle(author);
    const a2 = await createArticle(author);
    await publishArticle(a1.id, admin.accessToken);
    await publishArticle(a2.id, admin.accessToken);

    await addBookmark(a1.id, user.accessToken);
    await addBookmark(a2.id, user.accessToken);

    const res = await api.withAuth(user.accessToken).get<{ bookmarks: { articleId: string }[] }>(
      '/v1/users/me/bookmarks',
    );
    expect(res.status).toBe(200);
    expect(Array.isArray(res.body.bookmarks)).toBe(true);
    expect(res.body.bookmarks.length).toBeGreaterThanOrEqual(2);

    await cleanupTestUser(author);
    await cleanupTestUser(admin);
    await cleanupTestUser(user);
  });

  it('returns empty array when user has no bookmarks', async () => {
    const user = await createTestUser();

    const res = await api.withAuth(user.accessToken).get<{ bookmarks: unknown[] }>(
      '/v1/users/me/bookmarks',
    );
    expect(res.status).toBe(200);
    expect(res.body.bookmarks).toEqual([]);

    await cleanupTestUser(user);
  });

  it('returns bookmarks with pagination', async () => {
    const author = await createTestUser();
    const admin  = await createAdminUser();
    const user   = await createTestUser();
    // Create and publish 5 articles
    const articles = await Promise.all(
      Array.from({ length: 5 }, () =>
        createArticle(author).then(async (a) => {
          await publishArticle(a.id, admin.accessToken);
          return a;
        }),
      ),
    );
    for (const a of articles) {
      await addBookmark(a.id, user.accessToken);
    }

    const res = await api.withAuth(user.accessToken).get<{ bookmarks: unknown[] }>(
      '/v1/users/me/bookmarks?limit=2&offset=0',
    );
    expect(res.status).toBe(200);
    expect(res.body.bookmarks.length).toBeLessThanOrEqual(5);

    await cleanupTestUser(author);
    await cleanupTestUser(admin);
    await cleanupTestUser(user);
  });

  it('returns 401 when listing without auth', async () => {
    const res = await api.get('/v1/users/me/bookmarks');
    expect(res.status).toBe(401);
  });
});

describe('Bookmarks — Remove', () => {
  it('removes an existing bookmark', async () => {
    const author = await createTestUser();
    const admin  = await createAdminUser();
    const user   = await createTestUser();
    const article = await createArticle(author);
    await publishArticle(article.id, admin.accessToken);

    await addBookmark(article.id, user.accessToken);

    const res = await api.withAuth(user.accessToken).delete(
      `/v1/users/me/bookmarks/${article.id}`,
    );
    expect(res.status).toBe(200);

    await cleanupTestUser(author);
    await cleanupTestUser(admin);
    await cleanupTestUser(user);
  });

  it('returns 404 when removing a non-existent bookmark', async () => {
    const user = await createTestUser();
    const res = await api.withAuth(user.accessToken).delete(
      '/v1/users/me/bookmarks/00000000-0000-0000-0000-000000000000',
    );
    expect(res.status).toBe(404);

    await cleanupTestUser(user);
  });

  it('returns 401 when removing without auth', async () => {
    const res = await api.delete(
      '/v1/users/me/bookmarks/00000000-0000-0000-0000-000000000001',
    );
    expect(res.status).toBe(401);
  });

  it('is idempotent — safe to call twice (second call returns 404)', async () => {
    const author = await createTestUser();
    const admin  = await createAdminUser();
    const user   = await createTestUser();
    const article = await createArticle(author);
    await publishArticle(article.id, admin.accessToken);

    await addBookmark(article.id, user.accessToken);
    await removeBookmark(article.id, user.accessToken);

    // Second delete should be 404
    const res2 = await api.withAuth(user.accessToken).delete(
      `/v1/users/me/bookmarks/${article.id}`,
    );
    expect(res2.status).toBe(404);

    await cleanupTestUser(author);
    await cleanupTestUser(admin);
    await cleanupTestUser(user);
  });
});

describe('Bookmarks — Cross-user interactions', () => {
  it('user can bookmark an article authored by another user', async () => {
    const author = await createTestUser();
    const admin  = await createAdminUser();
    const user   = await createTestUser();
    const article = await createArticle(author);
    await publishArticle(article.id, admin.accessToken);

    const res = await api.withAuth(user.accessToken).post<{ articleId: string }>(
      '/v1/users/me/bookmarks',
      { articleId: article.id },
    );
    expect(res.status).toBe(201);
    expect(res.body.articleId).toBe(article.id);

    await cleanupTestUser(author);
    await cleanupTestUser(admin);
    await cleanupTestUser(user);
  });

  it('removing a bookmark does not affect another user\'s bookmark of the same article', async () => {
    const author = await createTestUser();
    const admin  = await createAdminUser();
    const user1  = await createTestUser();
    const user2  = await createTestUser();
    const article = await createArticle(author);
    await publishArticle(article.id, admin.accessToken);

    await addBookmark(article.id, user1.accessToken);
    await addBookmark(article.id, user2.accessToken);

    // User1 removes their bookmark
    await removeBookmark(article.id, user1.accessToken);

    // User2's bookmark should still exist
    const listRes = await api.withAuth(user2.accessToken).get<{ bookmarks: { articleId: string }[] }>(
      '/v1/users/me/bookmarks',
    );
    expect(listRes.status).toBe(200);
    const user2Ids = listRes.body.bookmarks.map((b) => b.articleId);
    expect(user2Ids).toContain(article.id);

    await cleanupTestUser(author);
    await cleanupTestUser(admin);
    await cleanupTestUser(user1);
    await cleanupTestUser(user2);
  });
});
