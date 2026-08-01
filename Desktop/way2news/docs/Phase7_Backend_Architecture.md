# Phase 7 — Backend Architecture
## Way2News Platform — NestJS Modular Monolith

---

## 1. Architectural Decision: Modular Monolith

### Why Modular Monolith

| Concern | Microservices | Modular Monolith |
|---|---|---|
| Deployment complexity | High (10+ services) | Low (1 service) |
| Development velocity | Slow (coordination overhead) | Fast (single codebase) |
| Inter-module latency | Network overhead | In-process calls |
| Operational cost | High | Low |
| Debugging | Distributed tracing required | Single stack traces |
| Team autonomy | Full independence | Module ownership |
| Scaling granularity | Per-service | Full app scale |

**Decision**: Start as modular monolith. Extract to microservices only if a module's resource demands justify independent deployment. The modular structure allows clean separation of concerns with zero network overhead, making it the right fit for Years 1–2 of operations.

---

## 2. Module Boundary Map

```
way2news-backend (NestJS Application)
│
├── @way2news/auth          Authentication & JWT management
├── @way2news/users          User accounts & preferences
├── @way2news/reporters      Reporter profiles & authentication
├── @way2news/editors        Editor accounts & RBAC
├── @way2news/articles       Article CRUD & workflow states
├── @way2news/categories     Category & district management
├── @way2news/media          Media upload, processing, storage
├── @way2news/feed           Feed generation & personalization
├── @way2news/search         OpenSearch indexing & querying
├── @way2news/notifications  Push/SMS/email notification service
├── @way2news/comments       Comment threads & moderation
├── @way2news/bookmarks      User bookmark management
├── @way2news/analytics      Event tracking & dashboards
├── @way2news/ai             Ollama integration wrapper
├── @way2news/recommendations  Content recommendations
├── @way2news/ads            Advertisement management
├── @way2news/moderation     Content moderation pipeline
├── @way2news/localization   Multi-language support
└── @way2news/audit          Audit logging
```

---

## 3. Module Dependency Graph

```
@way2news/auth          ← No internal deps
@way2news/users         ← @way2news/auth
@way2news/reporters     ← @way2news/auth, @way2news/users
@way2news/editors       ← @way2news/auth, @way2news/users
@way2news/categories    ← No internal deps
@way2news/media         ← @way2news/articles
@way2news/articles      ← @way2news/auth, @way2news/reporters,
                         @way2news/categories, @way2news/media,
                         @way2news/ai
@way2news/feed          ← @way2news/articles, @way2news/search,
                         @way2news/users
@way2news/search        ← @way2news/articles
@way2news/notifications ← @way2news/auth, @way2news/users,
                         @way2news/articles
@way2news/comments      ← @way2news/auth, @way2news/articles
@way2news/bookmarks     ← @way2news/auth, @way2news/articles
@way2news/analytics     ← All modules (event listeners)
@way2news/ai            ← No internal deps (Ollama HTTP client)
@way2news/recommendations ← @way2news/articles, @way2news/users
@way2news/ads           ← @way2news/articles
@way2news/moderation    ← @way2news/articles, @way2news/ai
@way2news/localization  ← @way2news/articles
@way2news/audit         ← All modules (event listeners)
```

---

## 4. Core Module Specifications

### 4.1 Auth Module

**Responsibility**: Authentication, JWT issuance, refresh tokens, device sessions, rate limiting

```
auth/
├── auth.controller.ts          # /auth/otp/send, /auth/otp/verify,
                                # /auth/refresh, /auth/logout
├── auth.service.ts             # OTP generation, verification, JWT creation
├── auth.module.ts
├── strategies/
│   ├── otp.strategy.ts         # Phone OTP validation strategy
│   ├── refresh.strategy.ts     # Refresh token strategy
│   └── jwt.strategy.ts         # Access token strategy
├── guards/
│   ├── jwt-auth.guard.ts       # Validates access token
│   ├── jwt-refresh.guard.ts    # Validates refresh token
│   └── rbac.guard.ts           # Role-based access control
├── decorators/
│   ├── current-user.decorator.ts  # Injects user from JWT
│   ├── roles.decorator.ts         # @Roles('admin', 'editor')
│   └── rate-limit.decorator.ts    # Per-route rate limiting
├── entities/
│   ├── otp.entity.ts           # OTP records (hashed, expired)
│   └── device-session.entity.ts # Active device sessions
├── dto/
│   ├── send-otp.dto.ts
│   ├── verify-otp.dto.ts
│   └── refresh-token.dto.ts
└── providers/
    └── otp-provider.interface.ts  # Abstract for SMS OTP sending
```

**OTP Flow**

```
POST /auth/otp/send
  Input: { phone: "+91XXXXXXXXXX" }
  └── Hash phone → lookup or create user
  └── Generate 6-digit OTP (TTL: 5 min)
  └── Hash OTP with bcrypt → store in DB
  └── Send OTP via SMS provider
  └── Return: { success: true, message: "OTP sent" }

POST /auth/otp/verify
  Input: { phone: "+91...", otp: "123456" }
  └── Fetch OTP record for phone
  └── bcrypt.compare(otp, storedHash)
  ├── Match → Mark OTP used → Generate JWTs
  │   ├── Access token (15 min): { sub: userId, role: "user", districtId }
  │   ├── Refresh token (7 days): { sub: userId, fingerprint: deviceId }
  │   └── Create device session record
  └── No match → Increment attempt counter → Reject after 3
  └── Return: { accessToken, refreshToken, user }
```

### 4.2 Articles Module

**Responsibility**: Article CRUD, state machine, feed generation, search indexing

```
articles/
├── articles.controller.ts
├── articles.service.ts
├── articles.module.ts
├── dto/
│   ├── create-article.dto.ts
│   ├── update-article.dto.ts
│   ├── publish-article.dto.ts
│   ├── article-query.dto.ts    # pagination, filters, sorting
│   └── article-response.dto.ts
├── entities/
│   └── article.entity.ts
├── repositories/
│   └── articles.repository.ts
├── state-machine/
│   └── article-state-machine.ts
├── events/
│   └── article.events.ts       # ArticlePublished, ArticleApproved, etc.
└── usecases/
    ├── create-article.usecase.ts
    ├── publish-article.usecase.ts
    └── get-feed.usecase.ts
```

**Article State Machine**

```
       ┌─────────┐
       │  draft   │
       └────┬─────┘
            │ reporter submits
            ▼
       ┌──────────┐
       │ pending  │◄──── editor rejects (changes_requested)
       └────┬─────┘      └── editor approves
            │ editor approves           │ reporter resubmits
            ▼                           ▼
       ┌──────────┐              ┌──────────┐
       │ approved │─────────────▶│ published│
       └────┬─────┘     scheduled └────┬─────┘
            │ editor schedules         │
            └──────────────────────────┘
            
       ┌────────────┐
       │rejected     │◄── editor rejects (final)
       └────────────┘
```

### 4.3 AI Module

**Responsibility**: Ollama integration — grammar, summary, tags, categories, translation

```
ai/
├── ai.module.ts
├── ai.service.ts
├── ai.controller.ts            # /ai/grammar, /ai/summary, /ai/tags
├── ollama/
│   ├── ollama.client.ts        # HTTP client to Ollama
│   ├── prompts/
│   │   ├── grammar.prompt.ts
│   │   ├── summary.prompt.ts
│   │   ├── tags.prompt.ts
│   │   ├── categories.prompt.ts
│   │   └── translate.prompt.ts
│   └── schemas/
│       └── ai-response.schema.ts
├── dto/
│   ├── grammar-check.dto.ts
│   ├── summary.dto.ts
│   ├── tags.dto.ts
│   └── categories.dto.ts
└── cache/
    └── ai-cache.service.ts     # Cache AI results by article hash
```

**Ollama Integration Pattern**

```typescript
// ollama.client.ts
@Injectable()
export class OllamaClient {
  constructor(private readonly http: HttpService) {}

  async complete<T>(
    model: string,
    systemPrompt: string,
    userPrompt: string,
    schema?: ZodSchema<T>,
  ): Promise<T> {
    const response = await this.http.post<OllamaResponse>(
      `${this.baseUrl}/api/generate`,
      {
        model,
        prompt: userPrompt,
        system: systemPrompt,
        stream: false,
        format: schema ? zodToJsonSchema(schema) : undefined,
      },
    ).toPromise();

    return JSON.parse(response.data.response);
  }
}
```

**AI Feature Endpoints**

| Endpoint | Model | Purpose |
|---|---|---|
| `POST /ai/grammar` |  3 8B | Grammar check, inline suggestions |
| `POST /ai/summary` |  3 8B | 50–80 word summary generation |
| `POST /ai/tags` |  3 8B | 5–10 keyword extraction |
| `POST /ai/categories` |  3 8B | Category classification + confidence |
| `POST /ai/translate` |  3 8B | Article translation to target language |
| `POST /ai/headline` |  3 8B | Headline quality scoring |

### 4.4 Notifications Module

**Responsibility**: Topic subscriptions, breaking news alerts, delivery queues, read status

```
notifications/
├── notifications.controller.ts
├── notifications.service.ts
├── notifications.module.ts
├── processors/
│   └── notification.processor.ts   # BullMQ worker
├── providers/
│   ├── notification-provider.interface.ts
│   ├── fcm.provider.ts
│   ├── apns.provider.ts
│   ├── sms.provider.ts
│   └── email.provider.ts
├── topic/
│   ├── topic-resolver.service.ts   # Resolves user subscriptions
│   └── topic-manager.service.ts    # Subscribe/unsubscribe
├── scheduling/
│   └── scheduled-notification.service.ts  # Cron-driven
├── entities/
│   ├── notification.entity.ts
│   ├── notification-topic.entity.ts
│   └── notification-delivery.entity.ts
└── dto/
    ├── create-notification.dto.ts
    └── subscribe.dto.ts
```

**Notification Delivery Architecture**

```
[Article Published Event]
  │
  ▼
NotificationService
  ├── isBreaking? → BreakingNewsStrategy
  ├── isScheduled? → ScheduledNotificationStrategy
  └── Normal → StandardNotificationStrategy
        │
        ▼
  TopicResolver
    ├── Query: users subscribed to 'breaking' OR
    │           district = article.district OR
    │           category = article.category
    ├── Deduplicate users (max 1 notification/article/user)
    └── Return: List<UserNotificationTarget>
        │
        ▼
  NotificationFactory
    ├── Personalize headline (first 50 chars)
    ├── Deep link: /article/:id
    └── Create Notification records (status: pending)
        │
        ▼
  BullMQ Queue (priority sorted)
    │
    ▼
  NotificationProcessor (worker)
    ├── Fetch notification record
    ├── Get user device tokens
    ├── Select provider per channel
    ├── Call provider.send()
    ├── Log delivery result
    └── Update notification.delivered_at
```

### 4.5 Search Module

**Responsibility**: OpenSearch index management, query building, result hydration

```
search/
├── search.controller.ts          # /search, /search/suggestions
├── search.service.ts
├── search.module.ts
├── indexer/
│   ├── article-indexer.service.ts
│   └── index-builder.ts          # Build OpenSearch index mapping
├── queries/
│   ├── text-search.query.ts
│   ├── geo-search.query.ts
│   └── faceted-search.query.ts
└── dto/
    └── search-query.dto.ts
```

**OpenSearch Index Mapping**

```json
{
  "mappings": {
    "properties": {
      "article_id": { "type": "keyword" },
      "headline": {
        "type": "text",
        "analyzer": "standard",
        "fields": {
          "keyword": { "type": "keyword" },
          "phonetic": { "type": "text", "analyzer": "phonetic" }
        }
      },
      "content": { "type": "text", "analyzer": "standard" },
      "summary": { "type": "text" },
      "tags": { "type": "keyword" },
      "reporter_name": { "type": "text" },
      "category": { "type": "keyword" },
      "district": { "type": "keyword" },
      "state": { "type": "keyword" },
      "language": { "type": "keyword" },
      "published_at": { "type": "date" },
      "view_count": { "type": "integer" },
      "engagement_score": { "type": "float" },
      "location": { "type": "geo_point" },
      "is_breaking": { "type": "boolean" },
      "media_count": { "type": "integer" }
    }
  }
}
```

### 4.6 Analytics Module

**Responsibility**: Event ingestion, aggregation, dashboard queries

```
analytics/
├── analytics.controller.ts
├── analytics.service.ts
├── analytics.module.ts
├── events/
│   ├── article-viewed.event.ts
│   ├── article-shared.event.ts
│   ├── article-bookmarked.event.ts
│   ├── notification-opened.event.ts
│   └── search-performed.event.ts
├── aggregators/
│   ├── daily-aggregator.service.ts   # Cron: roll up daily metrics
│   └── realtime-aggregator.service.ts # Redis-based realtime counts
└── dto/
    └── analytics-query.dto.ts
```

**Event Schema**

```typescript
interface PlatformEvent {
  id: UUID;
  type: EventType;
  userId?: UUID;
  articleId?: UUID;
  sessionId: string;
  metadata: Record<string, any>;
  timestamp: DateTime;
}

type EventType =
  | 'article.viewed'
  | 'article.shared'
  | 'article.bookmarked'
  | 'article.liked'
  | 'comment.added'
  | 'notification.sent'
  | 'notification.opened'
  | 'search.performed'
  | 'user.login'
  | 'feed.refresh';
```

---

## 5. Inter-Module Communication

### 5.1 Event-Driven Architecture

```
[Article Published]
  │
  ├── Event: ArticlePublishedEvent
  │   │
  │   ├── → Notifications Module: broadcast to subscribers
  │   ├── → Search Module: index new article
  │   ├── → Feed Module: invalidate feed cache
  │   └── → Analytics Module: log publication event
```

### 5.2 Shared Kernel

```
packages/shared/
├── types/
│   ├── article.types.ts
│   ├── user.types.ts
│   ├── notification.types.ts
│   └── media.types.ts
├── dtos/
│   └── common.dtos.ts
├── constants/
│   ├── article-status.enum.ts
│   ├── user-role.enum.ts
│   └── notification-channel.enum.ts
└── events/
    └── platform-events.ts
```

---

## 6. API Gateway Pattern

```
Internet
  │
  ▼
Cloudflare (CDN + DDoS protection)
  │
  ▼
Nginx (TLS termination, rate limiting)
  │
  ▼
NestJS App (single entry point)
  │
  ├── /auth/*          → AuthModule
  ├── /articles/*      → ArticlesModule
  ├── /feed/*          → FeedModule
  ├── /search/*        → SearchModule
  ├── /notifications/* → NotificationsModule
  ├── /users/*         → UsersModule
  ├── /reporters/*     → ReportersModule
  ├── /comments/*      → CommentsModule
  ├── /bookmarks/*     → BookmarksModule
  ├── /media/*         → MediaModule
  ├── /analytics/*     → AnalyticsModule
  ├── /admin/*         → AdminModule
  └── /ai/*            → AIModule
```

---

*End of Phase 7 — next: Phase 8 Database Design*