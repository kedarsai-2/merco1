/**
 * Test data factories — each method creates fresh, isolated data.
 * Follows the "tests own their data" principle from the test automation engineer rules.
 * Data is created via the API so parallel runs never share state.
 */
import { api, SERVICES, ApiResponse } from './api-client';

const CATEGORY_IDS: Record<string, string> = {
  Politics:     '00000000-0000-4000-8000-000000000001',
  Health:       '00000000-0000-4000-8000-000000000002',
  Business:     '00000000-0000-4000-8000-000000000003',
  Sports:       '00000000-0000-4000-8000-000000000004',
  Entertainment:'00000000-0000-4000-8000-000000000005',
  Technology:   '00000000-0000-4000-8000-000000000006',
};

const REGION_IDS: Record<string, string> = {
  Guntur:    '00000000-0000-4000-8000-000000000010',
  Hyderabad: '00000000-0000-4000-8000-000000000013',
  Chennai:   '00000000-0000-4000-8000-000000000014',
};

const DEFAULT_ARTICLE_CONTENT =
  'This is integration test article body content. It must be at least one hundred characters long to pass validation rules in the content service API.';

// ─── Auth factory ──────────────────────────────────────────────────────────────

export interface TestUser {
  email: string;
  /** Raw OTP — only available immediately after sendOtp. */
  otp?: string;
  accessToken: string;
  refreshToken: string;
  sub: string;
  roles: string[];
}

export type ArticleAuthor = Pick<TestUser, 'sub' | 'accessToken'>;

const _createdUsers = new Set<string>();
const _createdArticles = new Set<string>();

/** Generates a unique email per test run so parallel tests never collide. */
export function uniqueEmail(prefix = 'test'): string {
  return `${prefix}+${Date.now()}+${Math.random().toString(36).slice(2)}@integration.nexvaani.test`;
}

function decodeJwtPayload(token: string): Record<string, unknown> {
  const parts = token.split('.');
  if (parts.length !== 3) {
    return {};
  }
  const json = Buffer.from(parts[1].replace(/-/g, '+').replace(/_/g, '/'), 'base64').toString('utf8');
  try {
    return JSON.parse(json) as Record<string, unknown>;
  } catch {
    return {};
  }
}

export function decodeJwtSub(token: string): string {
  const payload = decodeJwtPayload(token);
  return typeof payload.sub === 'string' ? payload.sub : '';
}

function extractTokenFields(body: Record<string, unknown>): { accessToken: string; refreshToken: string } {
  return {
    accessToken: String(body.accessToken ?? body.access_token ?? ''),
    refreshToken: String(body.refreshToken ?? body.refresh_token ?? ''),
  };
}

/**
 * Registers + OTPs + verifies a fresh user.
 * Returns tokens so tests can immediately make authenticated requests.
 */
export async function createTestUser(
  email = uniqueEmail(),
  roles: string[] = ['user'],
): Promise<TestUser> {
  _createdUsers.add(email);

  // 1. Send OTP
  const sendRes = await api.post<{ maskedEmail: string }>(
    '/v1/auth/otp/send',
    { email },
    { service: 'user' },
  );
  if (sendRes.status !== 201 && sendRes.status !== 200) {
    throw new Error(`OTP send failed (${sendRes.status}): ${sendRes.rawBody}`);
  }

  // 2. Verify OTP (code is always "123456" in OTP_TEST_MODE)
  const verifyRes = await api.post<{
    access_token?: string;
    refresh_token?: string;
    accessToken?: string;
    refreshToken?: string;
    sub?: string;
    roles?: string[];
  }>(
    '/v1/auth/otp/verify',
    { email, otp: '123456', deviceName: 'integration-test' },
    { service: 'user' },
  );
  if (verifyRes.status !== 200 && verifyRes.status !== 201) {
    throw new Error(`OTP verify failed (${verifyRes.status}): ${verifyRes.rawBody}`);
  }

  const { accessToken, refreshToken } = extractTokenFields(verifyRes.body as Record<string, unknown>);
  const sub = decodeJwtSub(accessToken) || verifyRes.body.sub || email;
  const jwtRoles = decodeJwtPayload(accessToken).roles;

  return {
    email,
    otp: '123456',
    accessToken,
    refreshToken,
    sub,
    roles: Array.isArray(jwtRoles) ? (jwtRoles as string[]) : (verifyRes.body.roles ?? roles),
  };
}

/**
 * Creates a second, distinct user — useful for testing cross-user interactions
 * (e.g., user A bookmarks article from user B).
 */
export async function createSecondUser(): Promise<TestUser> {
  return createTestUser(uniqueEmail('second'));
}

/**
 * Obtains tokens for the seeded admin user (password grant via auth-service).
 * Uses the credentials from docker-compose.integration.yml.
 */
export async function createAdminUser(): Promise<TestUser> {
  const res = await api.post<{ access_token: string; refresh_token?: string; token_type: string; expires_in: number }>(
    '/v1/auth/token',
    {
      grant_type: 'password',
      username: 'admin@nexvaani.local',
      password: 'NexVaani@Admin2026!',
      scope: 'openid profile email',
    },
    { service: 'auth' },
  );
  if (res.status !== 200 && res.status !== 201) {
    throw new Error(`Admin token failed (${res.status}): ${res.rawBody}`);
  }
  const accessToken = res.body.access_token;
  return {
    email: 'admin@nexvaani.local',
    accessToken,
    refreshToken: res.body.refresh_token ?? '',
    sub: decodeJwtSub(accessToken) || 'admin@nexvaani.local',
    roles: ['admin'],
  };
}

// ─── Article factory ───────────────────────────────────────────────────────────

export interface TestArticle {
  id: string;
  title: string;
  authorId: string;
}

export async function createArticle(
  author: ArticleAuthor,
  overrides: Partial<{
    title: string;
    content: string;
    status: string;
    categoryId: string;
    regionId: string;
    published: boolean;
  }> = {},
): Promise<TestArticle> {
  const title = overrides.title ?? `IT Article ${Date.now()} ${Math.random().toString(36).slice(2)}`;
  const res = await api.withAuth(author.accessToken).post<{ id: string; title: string; authorId: string }>(
    '/v1/articles',
    {
      title,
      excerpt: `Excerpt for: ${title}`,
      content: overrides.content ?? DEFAULT_ARTICLE_CONTENT,
      categoryId: overrides.categoryId ?? CATEGORY_IDS.Politics,
      regionId: overrides.regionId ?? REGION_IDS.Hyderabad,
      authorId: author.sub,
      publisherId: '00000000-0000-4000-8000-000000000099',
      ...(overrides.status ? { status: overrides.status } : {}),
    },
    { service: 'content' },
  );
  if (res.status !== 201) {
    throw new Error(`Create article failed (${res.status}): ${res.rawBody}`);
  }
  const article = res.body as { id: string; title: string; authorId: string };
  _createdArticles.add(article.id);
  return article;
}

/** Publishes an article so it appears in the feed and is readable. */
export async function publishArticle(articleId: string, adminToken: string): Promise<void> {
  const res = await api.withAuth(adminToken).post(
    `/v1/articles/${articleId}/publish`,
    {},
    { service: 'content' },
  );
  if (res.status !== 200 && res.status !== 201) {
    throw new Error(`Publish article failed (${res.status}): ${res.rawBody}`);
  }
}

/** Approves an article — immediately publishes, or schedules if scheduledPublishAt is in the future. */
export async function approveArticle(
  articleId: string,
  adminToken: string,
  scheduledPublishAt?: string,
): Promise<void> {
  const res = await api.withAuth(adminToken).post(
    `/v1/articles/${articleId}/approve`,
    scheduledPublishAt ? { scheduledPublishAt } : {},
    { service: 'content' },
  );
  if (res.status !== 200 && res.status !== 201) {
    throw new Error(`Approve article failed (${res.status}): ${res.rawBody}`);
  }
}

/** Rejects an article in pending_review with a reason. */
export async function rejectArticle(
  articleId: string,
  adminToken: string,
  reason: string,
): Promise<void> {
  const res = await api.withAuth(adminToken).post(
    `/v1/articles/${articleId}/reject`,
    { reason },
    { service: 'content' },
  );
  if (res.status !== 200 && res.status !== 201) {
    throw new Error(`Reject article failed (${res.status}): ${res.rawBody}`);
  }
}

/** Requests changes on an article in pending_review. */
export async function requestArticleChanges(
  articleId: string,
  adminToken: string,
  reason: string,
): Promise<void> {
  const res = await api.withAuth(adminToken).post(
    `/v1/articles/${articleId}/request-changes`,
    { reason },
    { service: 'content' },
  );
  if (res.status !== 200 && res.status !== 201) {
    throw new Error(`Request changes failed (${res.status}): ${res.rawBody}`);
  }
}

/** Submits an article for review (reporter flow). */
export async function submitArticleForReview(articleId: string, userToken: string): Promise<void> {
  const res = await api.withAuth(userToken).post(
    `/v1/articles/${articleId}/submitForReview`,
    {},
    { service: 'content' },
  );
  if (res.status !== 200 && res.status !== 201) {
    throw new Error(`Submit for review failed (${res.status}): ${res.rawBody}`);
  }
}

// ─── Bookmark helpers ─────────────────────────────────────────────────────────

export async function addBookmark(articleId: string, userToken: string): Promise<void> {
  const res = await api.withAuth(userToken).post(
    `/v1/users/me/bookmarks`,
    { articleId },
    { service: 'user' },
  );
  if (res.status !== 201 && res.status !== 200) {
    throw new Error(`Add bookmark failed (${res.status}): ${res.rawBody}`);
  }
}

export async function removeBookmark(articleId: string, userToken: string): Promise<void> {
  const res = await api.withAuth(userToken).delete(
    `/v1/users/me/bookmarks/${articleId}`,
    { service: 'user' },
  );
  if (res.status !== 200 && res.status !== 204) {
    throw new Error(`Remove bookmark failed (${res.status}): ${res.rawBody}`);
  }
}

// ─── Comment helpers ───────────────────────────────────────────────────────────

export async function postComment(
  articleId: string,
  body: string,
  userToken: string,
): Promise<{ id: string; body: string }> {
  const res = await api.withAuth(userToken).post<{ id: string; body: string }>(
    `/v1/articles/${articleId}/comments`,
    { articleId, body },
    { service: 'content' },
  );
  if (res.status !== 201 && res.status !== 200) {
    throw new Error(`Post comment failed (${res.status}): ${res.rawBody}`);
  }
  return res.body;
}

// ─── Cleanup (called in afterEach / afterAll) ────────────────────────────────

/** Revokes the user's session (best-effort — don't fail tests in teardown). */
export async function cleanupTestUser(user: TestUser): Promise<void> {
  try {
    await api.withAuth(user.accessToken).post('/v1/auth/logout', {}, { service: 'user' });
  } catch {
    // ignore
  }
}

// ─── Query helpers ─────────────────────────────────────────────────────────────

/** Fetches articles filtered by status — used to assert article state changes. */
export async function listArticlesByStatus(
  status: string,
  token?: string,
): Promise<ApiResponse> {
  if (token) {
    return api.withAuth(token).get(`/v1/articles?status=${status}`, { service: 'content' });
  }
  return api.get(`/v1/articles?status=${status}`, { service: 'content' });
}
