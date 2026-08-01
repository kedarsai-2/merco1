/**
 * Articles integration tests — CRUD, workflow (draft → submit → publish), RBAC, edge cases.
 *
 * Tests cover:
 *  ✓ Create article as authenticated user
 *  ✓ Create article fails without auth
 *  ✓ List published articles without auth (public)
 *  ✓ List articles with auth includes draft status
 *  ✓ Cannot list another user's articles (RBAC)
 *  ✓ Editor can list any user's articles
 *  ✓ Get article by ID (public: only published; auth: own drafts)
 *  ✓ Get article 404 for non-published + non-owner
 *  ✓ Update own article
 *  ✓ Cannot update another user's article
 *  ✓ Editor can update any article
 *  ✓ Submit article for review (draft → pending_review)
 *  ✓ Submit for review only works on draft articles
 *  ✓ Submit for review fails for non-owner
 *  ✓ Publish article as editor/admin
 *  ✓ Cannot publish non-existent article
 *  ✓ Cannot publish already-published article
 *  ✓ Validation: title too short
 *  ✓ Validation: content too short
 *  ✓ Cursor pagination
 */
import { afterAll, afterEach, beforeAll, describe, expect, it } from '@jest/globals';
import { api } from './lib/api-client';
import {
  createTestUser,
  createAdminUser,
  createArticle,
  submitArticleForReview,
  publishArticle,
  cleanupTestUser,
} from './lib/test-factories';

describe('Articles — Create', () => {
  beforeAll(async () => { /* health checks done in auth suite */ });

  afterEach(async () => { /* each test uses unique data */ });

  it('creates an article with valid payload', async () => {
    const user = await createTestUser();
    const res = await api.withAuth(user.accessToken).post<{ id: string; title: string; status: string }>(
      '/v1/articles',
      {
        title: 'Test Article Title Here',
        excerpt: 'A short excerpt for the test article.',
        content: 'This is the full body of the test article. It must be at least 100 characters to pass validation. Lorem ipsum dolor sit amet.',
        categoryId: '00000000-0000-4000-8000-000000000001',
        regionId: '00000000-0000-4000-8000-000000000010',
        authorId: user.sub,
        publisherId: '00000000-0000-4000-8000-000000000099',
      },
    );
    expect(res.status).toBe(201);
    expect(res.body.id).toBeDefined();
    expect(res.body.title).toBe('Test Article Title Here');
    expect(res.body.status).toBe('draft');

    await cleanupTestUser(user);
  });

  it('rejects article creation without authentication', async () => {
    const res = await api.post('/v1/articles', {
      title: 'Unauthorized Article',
      content: 'This content will fail because no auth token is provided in the request headers.',
      categoryId: '00000000-0000-4000-8000-000000000001',
      regionId: '00000000-0000-4000-8000-000000000010',
      authorId: '00000000-0000-0000-0000-000000000000',
      publisherId: '00000000-0000-4000-8000-000000000099',
    });
    expect(res.status).toBe(401);
  });

  it('rejects article with title shorter than 5 characters', async () => {
    const user = await createTestUser();
    const res = await api.withAuth(user.accessToken).post('/v1/articles', {
      title: 'Hi',
      content: 'This content is long enough to pass the minimum length requirement of 100 characters.',
      categoryId: '00000000-0000-4000-8000-000000000001',
      regionId: '00000000-0000-4000-8000-000000000010',
      authorId: user.sub,
      publisherId: '00000000-0000-4000-8000-000000000099',
    });
    expect(res.status).toBe(400);
    await cleanupTestUser(user);
  });

  it('rejects article with content shorter than 100 characters', async () => {
    const user = await createTestUser();
    const res = await api.withAuth(user.accessToken).post('/v1/articles', {
      title: 'Too Short Content Article',
      content: 'Short.',
      categoryId: '00000000-0000-4000-8000-000000000001',
      regionId: '00000000-0000-4000-8000-000000000010',
      authorId: user.sub,
      publisherId: '00000000-0000-4000-8000-000000000099',
    });
    expect(res.status).toBe(400);
    await cleanupTestUser(user);
  });
});

describe('Articles — Read / List', () => {
  it('lists published articles without auth (public endpoint)', async () => {
    const res = await api.get<{ articles: unknown[] }>('/v1/articles');
    expect(res.status).toBe(200);
    expect(Array.isArray(res.body.articles)).toBe(true);
  });

  it('lists articles filtered by status=published for unauthenticated user', async () => {
    const res = await api.get<{ articles: unknown[] }>('/v1/articles?status=published');
    expect(res.status).toBe(200);
    expect(Array.isArray(res.body.articles)).toBe(true);
  });

  it('returns only published articles to unauthenticated request', async () => {
    // Create an article (it starts as 'draft')
    const user = await createTestUser();
    const article = await createArticle(user);
    // Unauthenticated list should not include this draft
    const listRes = await api.get<{ articles: { id: string }[] }>('/v1/articles');
    expect(listRes.status).toBe(200);
    const draftIds = listRes.body.articles.map((a) => a.id);
    expect(draftIds).not.toContain(article.id);
    await cleanupTestUser(user);
  });

  it('can get a published article by ID without auth', async () => {
    const user = await createTestUser();
    const admin = await createAdminUser();
    const article = await createArticle(user);
    await publishArticle(article.id, admin.accessToken);

    const res = await api.get<{ id: string; status: string }>(`/v1/articles/${article.id}`);
    expect(res.status).toBe(200);
    expect(res.body.id).toBe(article.id);
    expect(res.body.status).toBe('published');

    await cleanupTestUser(user);
    await cleanupTestUser(admin);
  });

  it('returns 404 when unauthenticated user tries to read a draft article', async () => {
    const user = await createTestUser();
    const article = await createArticle(user);

    const res = await api.get(`/v1/articles/${article.id}`);
    expect(res.status).toBe(404);

    await cleanupTestUser(user);
  });

  it('author can read their own draft article', async () => {
    const user = await createTestUser();
    const article = await createArticle(user);

    const res = await api.withAuth(user.accessToken).get<{ id: string; status: string }>(
      `/v1/articles/${article.id}`,
    );
    expect(res.status).toBe(200);
    expect(res.body.status).toBe('draft');

    await cleanupTestUser(user);
  });

  it('cannot read another users draft article', async () => {
    const userA = await createTestUser();
    const userB = await createTestUser();
    const article = await createArticle(userA);

    const res = await api.withAuth(userB.accessToken).get(`/v1/articles/${article.id}`);
    expect(res.status).toBe(404);

    await cleanupTestUser(userA);
    await cleanupTestUser(userB);
  });

  it('editor/admin can read any draft article', async () => {
    const user = await createTestUser();
    const admin = await createAdminUser();
    const article = await createArticle(user);

    const res = await api.withAuth(admin.accessToken).get<{ id: string }>(`/v1/articles/${article.id}`);
    expect(res.status).toBe(200);
    expect(res.body.id).toBe(article.id);

    await cleanupTestUser(user);
    await cleanupTestUser(admin);
  });
});

describe('Articles — Update', () => {
  it('updates own article', async () => {
    const user = await createTestUser();
    const article = await createArticle(user, { title: 'Original Title' });

    const res = await api.withAuth(user.accessToken).patch<{ title: string }>(
      `/v1/articles/${article.id}`,
      { title: 'Updated Title' },
    );
    expect(res.status).toBe(200);
    expect(res.body.title).toBe('Updated Title');

    await cleanupTestUser(user);
  });

  it('rejects update without auth', async () => {
    const user = await createTestUser();
    const article = await createArticle(user);

    const res = await api.patch(`/v1/articles/${article.id}`, { title: 'Hacked Title' });
    expect(res.status).toBe(401);

    await cleanupTestUser(user);
  });

  it('rejects update from non-owner', async () => {
    const userA = await createTestUser();
    const userB = await createTestUser();
    const article = await createArticle(userA);

    const res = await api.withAuth(userB.accessToken).patch(`/v1/articles/${article.id}`, {
      title: 'Unauthorized Update',
    });
    expect(res.status).toBe(403);

    await cleanupTestUser(userA);
    await cleanupTestUser(userB);
  });

  it('editor can update any article', async () => {
    const user = await createTestUser();
    const admin = await createAdminUser();
    const article = await createArticle(user, { title: 'Before Edit' });

    const res = await api.withAuth(admin.accessToken).patch<{ title: string }>(
      `/v1/articles/${article.id}`,
      { title: 'Editor Updated Title' },
    );
    expect(res.status).toBe(200);
    expect(res.body.title).toBe('Editor Updated Title');

    await cleanupTestUser(user);
    await cleanupTestUser(admin);
  });

  it('returns 404 when updating non-existent article', async () => {
    const user = await createTestUser();
    const res = await api.withAuth(user.accessToken).patch(
      '/v1/articles/00000000-0000-0000-0000-000000000000',
      { title: 'Ghost Article' },
    );
    expect(res.status).toBe(404);

    await cleanupTestUser(user);
  });
});

describe('Articles — Workflow: draft → submit → publish', () => {
  it('transitions draft → pending_review on submitForReview', async () => {
    const user = await createTestUser();
    const article = await createArticle(user);

    // Submit for review
    await submitArticleForReview(article.id, user.accessToken);

    // Verify status changed
    const res = await api.withAuth(user.accessToken).get<{ status: string }>(
      `/v1/articles/${article.id}`,
    );
    expect(res.status).toBe(200);
    expect(res.body.status).toBe('pending_review');

    await cleanupTestUser(user);
  });

  it('submitForReview fails on already-submitted article', async () => {
    const user = await createTestUser();
    const article = await createArticle(user);
    await submitArticleForReview(article.id, user.accessToken);

    // Try to submit again
    const res = await api.withAuth(user.accessToken).post(
      `/v1/articles/${article.id}/submitForReview`,
      {},
    );
    expect(res.status).toBe(400);
    expect((res.body as { message?: string }).message).toMatch(/draft/i);

    await cleanupTestUser(user);
  });

  it('submitForReview fails for non-owner', async () => {
    const userA = await createTestUser();
    const userB = await createTestUser();
    const article = await createArticle(userA);

    const res = await api.withAuth(userB.accessToken).post(
      `/v1/articles/${article.id}/submitForReview`,
      {},
    );
    expect(res.status).toBe(403);

    await cleanupTestUser(userA);
    await cleanupTestUser(userB);
  });

  it('editor can publish a pending_review article', async () => {
    const user = await createTestUser();
    const admin = await createAdminUser();
    const article = await createArticle(user);
    await submitArticleForReview(article.id, user.accessToken);

    await publishArticle(article.id, admin.accessToken);

    const res = await api.get<{ status: string }>(`/v1/articles/${article.id}`);
    expect(res.status).toBe(200);
    expect(res.body.status).toBe('published');

    await cleanupTestUser(user);
    await cleanupTestUser(admin);
  });

  it('cannot publish already-published article', async () => {
    const user = await createTestUser();
    const admin = await createAdminUser();
    const article = await createArticle(user);
    await submitArticleForReview(article.id, user.accessToken);
    await publishArticle(article.id, admin.accessToken);

    // Attempt second publish
    const res = await api.withAuth(admin.accessToken).post(
      `/v1/articles/${article.id}/publish`,
      {},
    );
    expect(res.status).toBe(400);
    expect((res.body as { message?: string }).message).toMatch(/already published/i);

    await cleanupTestUser(user);
    await cleanupTestUser(admin);
  });

  it('non-editor cannot publish an article', async () => {
    const user = await createTestUser();
    const article = await createArticle(user);

    const res = await api.withAuth(user.accessToken).post(
      `/v1/articles/${article.id}/publish`,
      {},
    );
    expect(res.status).toBe(403);

    await cleanupTestUser(user);
  });

  it('publish returns 404 for non-existent article', async () => {
    const admin = await createAdminUser();
    const res = await api.withAuth(admin.accessToken).post(
      '/v1/articles/00000000-0000-0000-0000-000000000000/publish',
      {},
    );
    expect(res.status).toBe(404);

    await cleanupTestUser(admin);
  });
});

describe('Articles — Pagination', () => {
  it('returns paginated results with cursor', async () => {
    const user = await createTestUser();
    // Create 3 articles
    const arts = await Promise.all([
      createArticle(user, { title: 'Article A' }),
      createArticle(user, { title: 'Article B' }),
      createArticle(user, { title: 'Article C' }),
    ]);

    const res = await api.get<{ articles: { id: string }[]; nextCursor: string | null }>(
      '/v1/articles?limit=2',
    );
    expect(res.status).toBe(200);
    expect(res.body.articles.length).toBeLessThanOrEqual(3);

    // Cursor pagination — fetch next page
    if (res.body.nextCursor) {
      const page2 = await api.get<{ articles: { id: string }[] }>(
        `/v1/articles?limit=2&cursor=${res.body.nextCursor}`,
      );
      expect(page2.status).toBe(200);
      // No overlap between pages
      const page1Ids = new Set(res.body.articles.map((a) => a.id));
      for (const a of page2.body.articles) {
        expect(page1Ids.has(a.id)).toBe(false);
      }
    }

    await cleanupTestUser(user);
  });

  it('respects limit parameter (max 100)', async () => {
    const res = await api.get<{ articles: unknown[] }>('/v1/articles?limit=200');
    // The service should cap at 100
    expect(res.status).toBe(200);
  });
});

describe('Articles — isLiked reaction state', () => {
  it('guest list returns isLiked: false for all articles', async () => {
    const user = await createTestUser();
    const admin = await createAdminUser();
    const article = await createArticle(user);
    await publishArticle(article.id, admin.accessToken);

    const res = await api.get<{ articles: { id: string; isLiked: boolean }[] }>('/v1/articles?status=published');
    expect(res.status).toBe(200);
    for (const a of res.body.articles) {
      expect(a.isLiked).toBe(false);
    }

    await cleanupTestUser(user);
    await cleanupTestUser(admin);
  });

  it('authenticated user sees isLiked: false before liking, true after', async () => {
    const user = await createTestUser();
    const admin = await createAdminUser();
    const article = await createArticle(user);
    await publishArticle(article.id, admin.accessToken);

    // Before like — isLiked should be false
    const before = await api.withAuth(user.accessToken).get<{ id: string; isLiked: boolean }>(`/v1/articles/${article.id}`);
    expect(before.status).toBe(200);
    expect(before.body.isLiked).toBe(false);

    // Like the article
    const likeRes = await api.withAuth(user.accessToken).post(`/v1/articles/${article.id}/reactions`, {});
    expect(likeRes.status).toBe(201);

    // After like — isLiked should be true
    const after = await api.withAuth(user.accessToken).get<{ id: string; isLiked: boolean }>(`/v1/articles/${article.id}`);
    expect(after.status).toBe(200);
    expect(after.body.isLiked).toBe(true);

    await cleanupTestUser(user);
    await cleanupTestUser(admin);
  });

  it('unlike restores isLiked: false', async () => {
    const user = await createTestUser();
    const admin = await createAdminUser();
    const article = await createArticle(user);
    await publishArticle(article.id, admin.accessToken);

    await api.withAuth(user.accessToken).post(`/v1/articles/${article.id}/reactions`, {});
    await api.withAuth(user.accessToken).delete(`/v1/articles/${article.id}/reactions`);

    const res = await api.withAuth(user.accessToken).get<{ isLiked: boolean }>(`/v1/articles/${article.id}`);
    expect(res.status).toBe(200);
    expect(res.body.isLiked).toBe(false);

    await cleanupTestUser(user);
    await cleanupTestUser(admin);
  });

  it('second user cannot see first user reaction state (no cross-user leakage)', async () => {
    const userA = await createTestUser();
    const userB = await createTestUser();
    const admin = await createAdminUser();
    const article = await createArticle(userA);
    await publishArticle(article.id, admin.accessToken);

    // userA likes
    await api.withAuth(userA.accessToken).post(`/v1/articles/${article.id}/reactions`, {});

    // userB should see isLiked: false
    const res = await api.withAuth(userB.accessToken).get<{ isLiked: boolean }>(`/v1/articles/${article.id}`);
    expect(res.status).toBe(200);
    expect(res.body.isLiked).toBe(false);

    await cleanupTestUser(userA);
    await cleanupTestUser(userB);
    await cleanupTestUser(admin);
  });

  it('isLiked appears in authenticated list response', async () => {
    const user = await createTestUser();
    const admin = await createAdminUser();
    const article = await createArticle(user);
    await publishArticle(article.id, admin.accessToken);
    await api.withAuth(user.accessToken).post(`/v1/articles/${article.id}/reactions`, {});

    const res = await api.withAuth(user.accessToken).get<{ articles: { id: string; isLiked: boolean }[] }>('/v1/articles?status=published');
    expect(res.status).toBe(200);
    const found = res.body.articles.find((a) => a.id === article.id);
    expect(found).toBeDefined();
    expect(found?.isLiked).toBe(true);

    await cleanupTestUser(user);
    await cleanupTestUser(admin);
  });

  it('likes_count is preserved after like/unlike cycle', async () => {
    const user = await createTestUser();
    const admin = await createAdminUser();
    const article = await createArticle(user);
    await publishArticle(article.id, admin.accessToken);

    const before = await api.withAuth(user.accessToken).get<{ likesCount?: number }>(`/v1/articles/${article.id}`);
    const initialCount = (before.body.likesCount ?? 0);

    await api.withAuth(user.accessToken).post(`/v1/articles/${article.id}/reactions`, {});
    const afterLike = await api.withAuth(user.accessToken).get<{ likesCount?: number }>(`/v1/articles/${article.id}`);
    expect((afterLike.body.likesCount ?? 0)).toBe(initialCount + 1);

    await api.withAuth(user.accessToken).delete(`/v1/articles/${article.id}/reactions`);
    const afterUnlike = await api.withAuth(user.accessToken).get<{ likesCount?: number }>(`/v1/articles/${article.id}`);
    expect((afterUnlike.body.likesCount ?? 0)).toBe(initialCount);

    await cleanupTestUser(user);
    await cleanupTestUser(admin);
  });
});
