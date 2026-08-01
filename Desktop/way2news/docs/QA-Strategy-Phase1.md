# QA Strategy - Way2News Phase 1

## Document Version
- **Version**: 1.0
- **Date**: July 6, 2026
- **Status**: Draft
- **Author**: QA Architect
- **Reviewers**: Engineering Manager, Principal Software Architect

---

## 1. Testing Philosophy

### Core Principles
1. **Shift-Left Testing**: Quality is everyone's responsibility, not just QA
2. **Test Pyramid**: Heavy unit testing, moderate integration testing, light E2E testing
3. **Automation First**: Automate repetitive tests, manual testing for exploratory
4. **Fast Feedback**: Tests run in CI, blocking merges on failures
5. **Living Documentation**: Tests serve as executable specifications
6. **Risk-Based Testing**: Focus testing effort on highest-risk areas

### Test Pyramid
```
       ╱╲
      ╱E2E╲          5% - Critical user flows
     ╱─────╲
    ╱Integr.╲       15% - Service contracts, API integration
   ╱─────────╲
  ╱   Unit    ╲    80% - Functions, components, utilities
 ╱─────────────╲
```

### Quality Gates
| Gate | Criteria | Blocking |
|------|----------|----------|
| **PR Review** | All tests passing, code reviewed | Yes |
| **CI Pipeline** | Build, lint, unit tests passing | Yes |
| **Staging Deploy** | Integration tests passing | Yes |
| **Production Deploy** | Smoke tests passing | Yes |
| **Post-Deploy** | Health checks passing | Yes |

---

## 2. Test Automation Strategy

### Automation Framework

```
┌─────────────────────────────────────────────────────────────┐
│                     TEST AUTOMATION STACK                     │
├─────────────────────────────────────────────────────────────┤
│                                                              │
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐    │
│  │ E2E Testing  │  │API Testing   │  │ Load Testing │    │
│  │ Playwright   │  │  Supertest   │  │   k6         │    │
│  └──────────────┘  └──────────────┘  └──────────────┘    │
│                                                              │
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐    │
│  │ Unit Testing │  │Integration   │  │Visual Testing│    │
│  │  Jest/Vitest │  │  Supertest   │  │Chromatic     │    │
│  └──────────────┘  └──────────────┘  └──────────────┘    │
│                                                              │
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐    │
│  │Security Scan │  │Accessibility │  │  Contract    │    │
│  │  OWASP ZAP   │  │   Axe        │  │  Pact        │    │
│  └──────────────┘  └──────────────┘  └──────────────┘    │
│                                                              │
└─────────────────────────────────────────────────────────────┘
```

### Tool Stack

| Category | Tool | Use Case |
|----------|------|----------|
| **Unit Testing** | Jest (Backend), Vitest (Frontend) | Fast unit tests |
| **Integration Testing** | Supertest, Testcontainers | API contract testing |
| **E2E Testing** | Playwright | Critical user flows |
| **Load Testing** | k6 | Performance/load testing |
| **Visual Testing** | Chromatic | Visual regression |
| **API Contract** | Pact | Consumer-driven contracts |
| **Security** | OWASP ZAP, Snyk | Vulnerability scanning |
| **Accessibility** | Axe, Lighthouse CI | WCAG compliance |
| **Mocking** | MSW (Mock Service Worker) | API mocking |

---

## 3. Unit Testing Strategy

### Backend Unit Tests (NestJS + Jest)

#### Test Coverage Requirements
```
├── Services             90%+ coverage
├── Controllers          80%+ coverage
├── Use Cases            95%+ coverage
├── Utilities            90%+ coverage
├── Helpers              90%+ coverage
└── Guards/Pipes         70%+ coverage (integration tested)
```

#### Example: Article Service Test
```typescript
// articles.service.spec.ts
describe('ArticlesService', () => {
  describe('createArticle', () => {
    it('should create article with valid data', async () => {
      // Arrange
      const createDto: CreateArticleDto = {
        title: 'Test Article',
        slug: 'test-article',
        content: 'Article content',
        regionId: 'region-uuid',
        categoryId: 'category-uuid'
      };

      // Act
      const result = await articlesService.create(createDto, 'user-uuid');

      // Assert
      expect(result).toMatchObject({
        title: 'Test Article',
        slug: 'test-article',
        status: 'draft'
      });
      expect(result.id).toBeDefined();
    });

    it('should throw error for duplicate slug in same region', async () => {
      const createDto: CreateArticleDto = {
        title: 'Test',
        slug: 'existing-slug',
        content: '...',
        regionId: 'region-uuid',
        categoryId: 'category-uuid'
      };

      await expect(
        articlesService.create(createDto, 'user-uuid')
      ).rejects.toThrow(ConflictException);
    });

    it('should validate required fields', async () => {
      const createDto = { content: '...' } as CreateArticleDto;

      await expect(
        articlesService.create(createDto, 'user-uuid')
      ).rejects.toThrow(BadRequestException);
    });
  });
});
```

#### Test Patterns
```typescript
// Arrange-Act-Assert pattern
describe('getArticleById', () => {
  it('should return article when found', async () => {
    // Arrange
    const mockArticle = buildMockArticle();
    jest.spyOn(repository, 'findOne').mockResolvedValue(mockArticle);

    // Act
    const result = await articlesService.getById('article-id');

    // Assert
    expect(result).toEqual(mockArticle);
    expect(repository.findOne).toHaveBeenCalledWith('article-id');
  });

  it('should throw NotFoundException when article not found', async () => {
    // Arrange
    jest.spyOn(repository, 'findOne').mockResolvedValue(null);

    // Act & Assert
    await expect(articlesService.getById('invalid-id'))
      .rejects.toThrow(NotFoundException);
  });
});
```

### Frontend Unit Tests (Vitest + React Testing Library)

#### Component Test Example
```typescript
// ArticleCard.test.tsx
import { render, screen } from '@testing-library/react';
import userEvent from '@testing-library/user-event';
import { ArticleCard } from './ArticleCard';

describe('ArticleCard', () => {
  const mockArticle = {
    id: 'article-uuid',
    title: 'Austin City Council Approves New Park',
    slug: 'austin-city-council-approves-new-park',
    excerpt: 'The city council voted unanimously...',
    featuredImageUrl: 'https://example.com/image.jpg',
    publishedAt: '2026-07-06T10:30:00.000Z',
    category: { name: 'Local News', slug: 'local-news' }
  };

  it('renders article title and excerpt', () => {
    render(<ArticleCard article={mockArticle} />);

    expect(screen.getByText('Austin City Council Approves New Park')).toBeInTheDocument();
    expect(screen.getByText('The city council voted unanimously...')).toBeInTheDocument();
  });

  it('calls onClick when card is clicked', async () => {
    const onClick = vi.fn();
    render(<ArticleCard article={mockArticle} onClick={onClick} />);

    await userEvent.click(screen.getByRole('article'));

    expect(onClick).toHaveBeenCalledWith('article-uuid');
  });

  it('shows bookmark button and handles bookmark toggle', async () => {
    const onBookmark = vi.fn();
    render(<ArticleCard article={mockArticle} onBookmark={onBookmark} />);

    const bookmarkButton = screen.getByRole('button', { name: /bookmark/i });
    expect(bookmarkButton).toBeInTheDocument();

    await userEvent.click(bookmarkButton);
    expect(onBookmark).toHaveBeenCalledWith('article-uuid');
  });

  it('shows reading time badge', () => {
    const articleWithTime = { ...mockArticle, readTimeMinutes: 5 };
    render(<ArticleCard article={articleWithTime} />);

    expect(screen.getByText('5 min read')).toBeInTheDocument();
  });
});
```

#### Hook Test Example
```typescript
// useAuth.test.ts
import { renderHook, waitFor } from '@testing-library/react';
import { useAuth } from './useAuth';
import { AuthProvider } from './AuthProvider';

describe('useAuth', () => {
  it('should return authenticated user', async () => {
    // Mock API response
    mockApi.get('/auth/me').mockResolvedValue({
      id: 'user-uuid',
      email: 'user@example.com',
      firstName: 'John'
    });

    const { result } = renderHook(() => useAuth(), {
      wrapper: AuthProvider
    });

    await waitFor(() => {
      expect(result.current.user).toBeTruthy();
      expect(result.current.user.email).toBe('user@example.com');
    });
  });
});
```

---

## 4. Integration Testing Strategy

### API Integration Tests (Supertest)

```typescript
// articles.e2e-spec.ts
import { Test, TestingModule } from '@nestjs/testing';
import { INestApplication } from '@nestjs/common';
import * as request from 'supertest';
import { ArticlesModule } from './articles.module';
import { getRepositoryToken } from '@nestjs/typeorm';

describe('ArticlesController (e2e)', () => {
  let app: INestApplication;

  beforeAll(async () => {
    const moduleFixture: TestingModule = await Test.createTestingModule({
      imports: [ArticlesModule],
    })
    .overrideProvider(getRepositoryToken(Article))
    .useValue(mockArticleRepository)
    .compile();

    app = moduleFixture.createNestApplication();
    await app.init();
  });

  it('/articles (GET) should return list of articles', () => {
    mockArticleRepository.find.mockReturnValue([mockArticle]);

    return request(app.getHttpServer())
      .get('/articles')
      .expect(200)
      .expect((res) => {
        expect(res.body.success).toBe(true);
        expect(res.body.data.items).toHaveLength(1);
      });
  });

  it('/articles (POST) should create article when authenticated', () => {
    const authToken = 'valid-jwt-token';

    return request(app.getHttpServer())
      .post('/articles')
      .set('Authorization', `Bearer ${authToken}`)
      .send(createArticleDto)
      .expect(201)
      .expect((res) => {
        expect(res.body.data.title).toBe('Test Article');
      });
  });

  it('/articles/:id (GET) should return 404 for non-existent article', () => {
    mockArticleRepository.findOne.mockReturnValue(null);

    return request(app.getHttpServer())
      .get('/articles/non-existent-id')
      .expect(404);
  });
});
```

### Database Integration Tests (Testcontainers)

```typescript
// articles-db.integration-spec.ts
import { PostgreSqlContainer } from 'testcontainers';
import { createConnection, getRepository } from 'typeorm';

describe('ArticlesRepository Integration', () => {
  let container: PostgreSqlContainer;
  let connection: Connection;

  beforeAll(async () => {
    container = await new PostgreSqlContainer()
      .withDatabase('test_db')
      .withUsername('test_user')
      .withPassword('test_password')
      .start();

    connection = await createConnection({
      type: 'postgres',
      host: container.getHost(),
      port: container.getPort(),
      database: container.getDatabase(),
      username: container.getUsername(),
      password: container.getPassword(),
      entities: [Article],
      synchronize: true
    });
  });

  afterAll(async () => {
    await connection.close();
    await container.stop();
  });

  it('should persist and retrieve article', async () => {
    const article = new Article();
    article.title = 'Test Article';
    article.content = 'Test content';
    article.slug = 'test-article';

    const repo = getRepository(Article);
    await repo.save(article);

    const found = await repo.findOne({ where: { slug: 'test-article' } });
    expect(found).toBeDefined();
    expect(found.title).toBe('Test Article');
  });

  it('should enforce unique slug constraint', async () => {
    const article1 = new Article({ slug: 'same-slug', title: 'First' });
    const article2 = new Article({ slug: 'same-slug', title: 'Second' });

    await getRepository(Article).save(article1);
    await expect(getRepository(Article).save(article2)).rejects.toThrow();
  });
});
```

---

## 5. E2E Testing Strategy

### Critical User Flows

```
┌─────────────────────────────────────────────────────────┐
│                E2E TEST COVERAGE                        │
├─────────────────────────────────────────────────────────┤
│                                                         │
│  🔴 CRITICAL (Must be E2E tested)                      │
│  ┌─────────────────────────────────────────────────┐   │
│  │ User Registration & Login                         │   │
│  │ Browse & Read Article                             │   │
│  │ Search & Filter                                   │   │
│  │ Subscribe to Premium                              │   │
│  │ Publisher Onboarding & Publish                     │   │
│  │ Payment Flow                                      │   │
│  └─────────────────────────────────────────────────┘   │
│                                                         │
│  🟡 IMPORTANT (Integration tested)                      │
│  ┌─────────────────────────────────────────────────┐   │
│  │ Comment & Engagement                              │   │
│  │ Notification Preferences                          │   │
│  │ User Profile & Settings                           │   │
│  │ Admin Moderation                                  │   │
│  └─────────────────────────────────────────────────┘   │
│                                                         │
│  🟢 NICE-TO-HAVE (Unit tested)                          │
│  ┌─────────────────────────────────────────────────┐   │
│  │ Advanced Search                                   │   │
│  │ Analytics Dashboard                               │   │
│  │ Publisher Revenue Reports                         │   │
│  └─────────────────────────────────────────────────┘   │
│                                                         │
└─────────────────────────────────────────────────────────┘
```

### Playwright E2E Test Example
```typescript
// user-journey.spec.ts
import { test, expect } from '@playwright/test';

test.describe('User Journey', () => {
  test.describe('Registration Flow', () => {
    test('should complete user registration', async ({ page }) => {
      // Navigate to registration page
      await page.goto('/register');

      // Fill registration form
      await page.fill('[data-testid="email"]', 'test@example.com');
      await page.fill('[data-testid="password"]', 'SecureP@ss1!');
      await page.fill('[data-testid="firstName"]', 'John');
      await page.fill('[data-testid="lastName"]', 'Doe');

      // Select region
      await page.click('[data-testid="region-select"]');
      await page.click('text=Austin, TX');

      // Submit
      await page.click('[data-testid="register-button"]');

      // Verify success
      await expect(page).toHaveURL('/feed');
      await expect(page.locator('[data-testid="user-menu"]')).toBeVisible();
    });

    test('should show error for invalid email', async ({ page }) => {
      await page.goto('/register');
      await page.fill('[data-testid="email"]', 'invalid-email');
      await page.click('[data-testid="register-button"]');

      await expect(page.locator('[data-testid="email-error"]'))
        .toContainText('Invalid email address');
    });
  });

  test.describe('Article Reading Flow', () => {
    test('should allow reading article and leaving comment', async ({ page }) => {
      // Given: User is logged in
      await login(page, 'user@example.com', 'password');

      // When: Navigate to article
      await page.goto('/articles/austin-city-council-approves-new-park');

      // Then: Article content is visible
      await expect(page.locator('[data-testid="article-title"]'))
        .toContainText('Austin City Council Approves New Park');
      await expect(page.locator('[data-testid="article-content"]')).toBeVisible();

      // When: Scroll to comments
      await page.locator('[data-testid="article-content"]').scrollToBottom();

      // Then: Comments section is visible
      await expect(page.locator('[data-testid="comments-section"]')).toBeVisible();

      // When: Add comment
      await page.fill('[data-testid="comment-input"]', 'Great article!');
      await page.click('[data-testid="submit-comment"]');

      // Then: Comment appears
      await expect(page.locator('text=Great article!')).toBeVisible();
    });
  });

  test.describe('Premium Subscription Flow', () => {
    test('should complete premium subscription', async ({ page }) => {
      await login(page, 'user@example.com', 'password');

      // Navigate to pricing
      await page.goto('/pricing');

      // Select premium plan
      await page.click('[data-testid="premium-plan"]');

      // Proceed to checkout
      await page.click('[data-testid="subscribe-button"]');

      // Fill payment info (test card)
      await page.fill('[data-testid="card-number"]', '4242424242424242');
      await page.fill('[data-testid="card-expiry"]', '12/28');
      await page.fill('[data-testid="card-cvc"]', '123');

      // Submit
      await page.click('[data-testid="submit-payment"]');

      // Verify success
      await expect(page).toHaveURL('/subscription/success');
      await expect(page.locator('text=Subscription Active')).toBeVisible();

      // Verify premium badge appears in header
      await expect(page.locator('[data-testid="premium-badge"]')).toBeVisible();
    });
  });

  test.describe('Mobile Responsiveness', () => {
    test('should display mobile navigation', async ({ page }) => {
      await page.setViewportSize({ width: 375, height: 667 });
      await page.goto('/');

      await expect(page.locator('[data-testid="mobile-nav"]')).toBeVisible();
      await expect(page.locator('[data-testid="desktop-nav"]')).toBeHidden();
    });
  });
});

// Helper function for authentication
async function login(page: Page, email: string, password: string) {
  await page.goto('/login');
  await page.fill('[data-testid="email"]', email);
  await page.fill('[data-testid="password"]', password);
  await page.click('[data-testid="login-button"]');
  await page.waitForURL('/feed');
}
```

---

## 6. Performance Testing Strategy

### Load Testing (k6)

```javascript
// load-test.js
import http from 'k6/http';
import { check, sleep } from 'k6';
import { Rate, Trend } from 'k6/metrics';

// Custom metrics
const errorRate = new Rate('errors');
const articleLoadTime = new Trend('article_load_time');

export const options = {
  stages: [
    { duration: '2m', target: 50 },   // Ramp up to 50 users
    { duration: '5m', target: 50 },   // Steady state at 50 users
    { duration: '2m', target: 200 },  // Ramp up to 200 users
    { duration: '5m', target: 200 },  // Steady state at 200 users
    { duration: '2m', target: 500 },  // Spike to 500 users
    { duration: '2m', target: 0 },    // Ramp down to 0 users
  ],
  thresholds: {
    http_req_duration: ['p(95)<500'],  // 95% of requests under 500ms
    http_req_failed: ['rate<0.01'],    // Less than 1% errors
    errors: ['rate<0.01'],             // Custom error rate
  },
};

export default function () {
  // Test 1: Get article feed
  const feedRes = http.get(`${__ENV.API_URL}/v1/articles?limit=20`);
  check(feedRes, {
    'feed status is 200': (r) => r.status === 200,
    'feed has items': (r) => r.json('data.items.length') > 0,
  });
  errorRate.add(feedRes.status !== 200);

  // Test 2: Get single article
  const articleRes = http.get(`${__ENV.API_URL}/v1/articles/${__ENV.ARTICLE_ID}`);
  check(articleRes, {
    'article status is 200': (r) => r.status === 200,
    'article has title': (r) => r.json('data.title') !== '',
  });
  articleLoadTime.add(articleRes.timings.duration);

  // Test 3: Search
  const searchRes = http.get(`${__ENV.API_URL}/v1/search?q=austin`);
  check(searchRes, {
    'search status is 200': (r) => r.status === 200,
  });

  sleep(1);
}
```

### Performance Budgets
| Metric | Target | Alert Threshold |
|--------|--------|-----------------|
| **Page Load (LCP)** | < 2.5s | > 4.0s |
| **First Input Delay (FID)** | < 100ms | > 200ms |
| **Cumulative Layout Shift (CLS)** | < 0.1 | > 0.25 |
| **API Response (P95)** | < 500ms | > 1s |
| **Database Query (P95)** | < 50ms | > 200ms |

---

## 7. Security Testing Strategy

### OWASP Top 10 Testing

| Risk | Test Method | Frequency |
|------|-------------|-----------|
| **Broken Access Control** | Burp Suite, manual testing | Every release |
| **Cryptographic Failures** | SSL Labs, cipher scanning | Monthly |
| **Injection** | SQLMap, manual SQL injection | Every release |
| **Insecure Design** | Threat modeling, design review | Per feature |
| **Security Misconfiguration** | OWASP ZAP baseline scan | Weekly |
| **Vulnerable Components** | Snyk, npm audit | Daily (CI) |
| **Auth & Session Flaws** | Manual, Burp Suite | Every release |
| **Software/Data Integrity** | SRI verification, supply chain | Monthly |
| **Logging Failures** | Log analysis, SIEM | Continuous |
| **SSRF** | Burp Suite, port scanning | Every release |

### Penetration Testing Schedule
| Test Type | Frequency | Scope |
|-----------|-----------|-------|
| **Automated Scan** | Weekly | Full application surface |
| **Manual Pentest** | Quarterly | Critical features only |
| **Bug Bounty** | Continuous | Public program |
| **Red Team Exercise** | Semi-annually | Full infrastructure |

---

## 8. Accessibility Testing Strategy

### WCAG 2.1 AA Compliance Testing

#### Automated Testing (Axe)
```typescript
// a11y.test.ts
import { test, expect } from '@playwright/test';
import AxeBuilder from '@axe-core/playwright';

test('homepage should not have accessibility violations', async ({ page }) => {
  await page.goto('/');

  const accessibilityScanResults = await new AxeBuilder({ page })
    .withTags(['wcag2a', 'wcag2aa', 'wcag21aa'])
    .analyze();

  expect(accessibilityScanResults.violations).toEqual([]);
});

test('article page should be keyboard navigable', async ({ page }) => {
  await page.goto('/articles/test-article');

  // Tab through interactive elements
  await page.keyboard.press('Tab');
  expect(await page.evaluate(() => document.activeElement.tagName))
    .toBe('A'); // First focusable element should be a link

  // All interactive elements should be reachable
  const focusableCount = await page.evaluate(() => {
    return document.querySelectorAll(
      'button, [href], input, select, textarea, [tabindex]:not([tabindex="-1"])'
    ).length;
  });

  expect(focusableCount).toBeGreaterThan(0);
});
```

#### Manual Accessibility Testing Checklist
- [ ] All images have meaningful alt text
- [ ] All form inputs have labels
- [ ] Color contrast ratio ≥ 4.5:1 for normal text
- [ ] Focus indicators visible on all interactive elements
- [ ] Content readable at 200% zoom
- [ ] No keyboard traps
- [ ] Skip to main content link works
- [ ] Headings in logical order (h1 → h6)
- [ ] ARIA landmarks present
- [ ] Screen reader testing with NVDA/JAWS/VoiceOver
- [ ] Touch targets ≥ 44×44px

### Accessibility Test Suite in CI
```yaml
# .github/workflows/accessibility.yml
name: Accessibility Testing

on: [push, pull_request]

jobs:
  accessibility:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - uses: actions/setup-node@v4
      - run: npm ci
      - run: npm run build
      - run: npx playwright test a11y.spec.ts
      - uses: actions/upload-artifact@v4
        if: failure()
        with:
          name: a11y-report
          path: accessibility-report.html
```

---

## 9. Test Data Management

### Test Data Strategy

```
┌─────────────────────────────────────────────────────────────┐
│                     TEST DATA PYRAMID                        │
├─────────────────────────────────────────────────────────────┤
│                                                              │
│   Unit Tests:     In-memory mocks, factory functions         │
│   Integration:    Testcontainers, isolated DB per test       │
│   E2E Tests:      Dedicated staging environment               │
│   Load Tests:     Anonymized production clone                 │
│                                                              │
└─────────────────────────────────────────────────────────────┘
```

### Factory Functions (Test Data Builders)
```typescript
// factories/article.factory.ts
export const ArticleFactory = {
  build: (overrides?: Partial<Article>): Article => ({
    id: 'test-article-uuid',
    title: 'Test Article',
    slug: 'test-article',
    excerpt: 'Test excerpt',
    content: '<p>Test content</p>',
    authorId: 'test-user-uuid',
    publisherId: 'test-publisher-uuid',
    regionId: 'test-region-uuid',
    categoryId: 'test-category-uuid',
    status: 'published',
    publishedAt: new Date('2026-07-06T10:00:00.000Z'),
    viewsCount: 100,
    likesCount: 5,
    commentsCount: 2,
    ...overrides,
  }),

  buildMany: (count: number, overrides?: Partial<Article>): Article[] =>
    Array.from({ length: count }, () => ArticleFactory.build(overrides)),
};

// Usage in tests
const article = ArticleFactory.build({ status: 'draft' });
const articles = ArticleFactory.buildMany(10, { regionId: 'austin-uuid' });
```

### Database Seeding
```typescript
// test-seeds.ts
export async function seedTestData(database: Connection) {
  // Regions
  await database.getRepository(Region).save([
    { id: 'austin-uuid', name: 'Austin, TX', slug: 'austin-tx', active: true },
    { id: 'dallas-uuid', name: 'Dallas, TX', slug: 'dallas-tx', active: true },
  ]);

  // Users
  await database.getRepository(User).save([
    { id: 'user-1', email: 'user1@test.com', regionId: 'austin-uuid', status: 'active' },
    { id: 'user-2', email: 'user2@test.com', regionId: 'austin-uuid', status: 'active' },
  ]);

  // Publishers
  await database.getRepository(Publisher).save([
    { id: 'pub-1', name: 'Austin Tribune', regionId: 'austin-uuid', status: 'active', verified: true },
  ]);

  // Articles
  await database.getRepository(Article).save(
    ArticleFactory.buildMany(50, { regionId: 'austin-uuid' })
  );
}
```

---

## 10. CI/CD Integration

### Test Pipeline in GitHub Actions

```yaml
# .github/workflows/test.yml
name: Test Pipeline

on:
  push:
    branches: [main, develop]
  pull_request:
    branches: [main]

jobs:
  unit-tests:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - uses: actions/setup-node@v4
        with:
          node-version: '22'
          cache: 'npm'

      - run: npm ci
      - run: npm run test:unit
      - run: npm run test:coverage

      - uses: codecov/codecov-action@v4
        with:
          files: ./coverage/lcov.info
          flags: unit
          fail_ci_if_error: true

  integration-tests:
    runs-on: ubuntu-latest
    services:
      postgres:
        image: postgres:16
        env:
          POSTGRES_DB: test_db
          POSTGRES_USER: test_user
          POSTGRES_PASSWORD: test_password
        ports:
          - 5432:5432

      redis:
        image: redis:7-alpine
        ports:
          - 6379:6379

    steps:
      - uses: actions/checkout@v4
      - uses: actions/setup-node@v4
        with:
          node-version: '22'

      - run: npm ci
      - run: npm run build
      - run: npm run test:integration
        env:
          DATABASE_URL: postgresql://test_user:test_password@localhost:5432/test_db
          REDIS_URL: redis://localhost:6379

  e2e-tests:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - uses: actions/setup-node@v4
        with:
          node-version: '22'

      - run: npm ci
      - run: npm run build
      - run: npx playwright install --with-deps chromium
      - run: npx playwright test
        env:
          BASE_URL: http://localhost:3000
          API_URL: http://localhost:3001

      - uses: actions/upload-artifact@v4
        if: failure()
        with:
          name: playwright-report
          path: playwright-report/

  security-scan:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - uses: snyk/actions/node@master
        with:
          file: package.json
          args: --severity-threshold=high

      - run: npm audit --audit-level=high

  accessibility-scan:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - uses: actions/setup-node@v4
      - run: npm ci && npm run build

      - run: npx playwright install --with-deps chromium
      - run: npx playwright test a11y.spec.ts
```

---

## 11. Test Metrics & Reporting

### Key QA Metrics

| Metric | Target | Measurement |
|--------|--------|-------------|
| **Test Coverage** | >80% | Codecov |
| **Test Pass Rate** | 100% | CI pipeline |
| **Escape Rate** | <5% | Production bugs / Total bugs |
| **Bug Reopen Rate** | <5% | Reopened bugs / Total fixes |
| **Mean Time to Detect (MTTD)** | <1 hour | Bug logging → discovery |
| **Mean Time to Resolve (MTTR)** | <24 hours (P1) | Bug discovery → fix |
| **Flaky Test Rate** | <2% | Flaky tests / Total tests |
| **Test Execution Time** | <10 min (unit), <30 min (e2e) | CI pipeline |

### Test Report Dashboard
```
┌──────────────────────────────────────────────────────────┐
│                   QA METRICS DASHBOARD                     │
├──────────────────────────────────────────────────────────┤
│ Test Coverage         ████████████░░░░░░  80.5%           │
│ Pass Rate (Today)     ████████████████░  99.2%           │
│ Open Bugs (Critical)  ░░░░░░░░░░░░░░░░░  0               │
│ Open Bugs (High)      ████░░░░░░░░░░░░░  4               │
│ MTTR (P1)             ██████░░░░░░░░░░░  6h              │
│ Flaky Tests           ██░░░░░░░░░░░░░░░  12              │
│ Test Execution Time   ████████████░░░░░  8m 32s          │
└──────────────────────────────────────────────────────────┘
```

---

## Conclusion

This QA strategy provides a comprehensive testing framework ensuring Way2News delivers a reliable, secure, and high-quality product. The shift-left approach, combined with a balanced test pyramid, ensures quality is built in from the start rather than tested in at the end.

The strategy is designed to scale with the product, with clear metrics and gates ensuring that only high-quality code reaches production.

---

*Document Approved by QA Leadership*

_________________________
QA Architect, Way2News

_________________________
VP Engineering, Way2News

_________________________
Engineering Manager, Way2News