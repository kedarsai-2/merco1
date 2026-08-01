# Phase 2 — Information Architecture
## Way2News Platform Structure

---

## 1. Global Information Architecture

```mermaid
graph TD
    A[Users] --> B[Mobile Apps]
    C[Reporters] --> B
    D[Editors] --> E[Web Dashboard]
    F[Admins] --> E
    G[Super Admin] --> E
    
    B --> H[Backend API]
    E --> H
    H --> I[PostgreSQL]
    H --> J[Redis]
    H --> K[OpenSearch]
    H --> L[Ollama]
    H --> M[BullMQ]
    H --> N[Cloudflare R2]
    H --> O[Notification Service]
```

### 1.1 Access Patterns

| Application | Primary Access | Secondary Access | Unique Features |
|---|---|---|---|
| User Mobile App | Feed discovery, reading | Search, notifications | Offline mode, TTS |
| Reporter App | Content creation | Assignments, analytics | Draft sync, media upload |
| Admin Dashboard | Content moderation | User management | Bulk actions, analytics |
| Editor Dashboard | Content workflow | Scheduling | Trending override, notifications |

---

## 2. Content Model

### 2.1 Entity Relationship Diagram

```mermaid
erDiagram
    users ||--o{ user_sessions : "1:N"
    users ||--o{ user_preferences : "1:N"
    users ||--o{ bookmarks : "1:N"
    users ||--o{ notifications : "1:N"
    users ||--o{ comments : "1:N"
    
    reporters ||--o{ articles : "1:N"
    reporters ||--o{ media : "1:N"
    
    articles ||--o{ article_media : "1:N"
    articles ||--o{ article_tags : "1:N"
    articles ||--o{ comments : "1:N"
    articles ||--o{ views : "1:N"
    articles ||--o{ notifications : "1:N"
    
    categories ||--o{ articles : "1:N"
    categories ||--o{ user_preferences : "1:N"
    
    districts ||--o{ articles : "1:N"
    districts ||--o{ user_preferences : "1:N"
    
    notifications ||--o{ notification_deliveries : "1:N"
    notifications ||--o{ notification_reads : "1:N"
```

### 2.2 Core Entities

#### Users
```typescript
interface User {
  id: UUID
  phone_number: VARCHAR(15) UNIQUE
  device_token?: VARCHAR(255)
  language: ENUM['en', 'te', 'ta', 'kn', 'ml']
  district_id: UUID
  created_at: TIMESTAMP
  last_login: TIMESTAMP
  is_active: BOOLEAN
  notification_preferences: JSONB
}
```

#### Articles
```typescript
interface Article {
  id: UUID
  headline: VARCHAR(255) NOT NULL
  summary: TEXT NOT NULL
  content: TEXT NOT NULL
  status: ENUM['draft', 'pending', 'approved', 'rejected', 'published']
  reporter_id: UUID
  category_id: UUID
  district_id: UUID
  created_at: TIMESTAMP
  updated_at: TIMESTAMP
  published_at: TIMESTAMP
  estimated_read_time: INTEGER // minutes
  view_count: INTEGER DEFAULT 0
  tags: STRING[] // JSONB array
  ai_summary: TEXT
  ai_tags: STRING[]
  location?: GEOMETRY(Point, 4326)
}
```

#### Media
```typescript
interface Media {
  id: UUID
  article_id: UUID
  type: ENUM['image', 'video', 'audio']
  filename: VARCHAR(255)
  storage_path: VARCHAR
  mime_type: VARCHAR(100)
  size: INTEGER // bytes
  width?: INTEGER
  height?: INTEGER
  duration?: INTEGER // seconds for video/audio
  caption?: TEXT
  ai_extracted_text?: TEXT
}
```

#### Categories & Districts
```typescript
interface Category {
  id: UUID
  name: VARCHAR(50) NOT NULL
  slug: VARCHAR(50) UNIQUE NOT NULL
  icon?: VARCHAR(20)
  color?: VARCHAR(7) // hex
  parent_id?: UUID
  sort_order: INTEGER DEFAULT 0
}

interface District {
  id: UUID
  state_id: UUID
  name: VARCHAR(100) NOT NULL
  code: VARCHAR(10) UNIQUE NOT NULL
  center_point: GEOMETRY(Point, 4326)
  population: INTEGER
  area_km2: INTEGER
}
```

---

## 3. Data Access Patterns

### 3.1 User Feed

1. **Initial Feed Load**
   ```sql
   SELECT a.*, r.name as reporter_name, r.avatar_url
   FROM articles a
   JOIN reporters r ON a.reporter_id = r.id
   WHERE a.status = 'published'
   AND a.published_at <= NOW()
   AND (a.district_id = :user_district OR a.category_id IN :user_categories)
   ORDER BY a.published_at DESC
   LIMIT 20
   OFFSET 0;
   ```

2. **Infinite Scroll**
   - Fetch next page using `last_published_at` cursor
   - Prefetch next page 300ms before scroll end
   - Cache 3 pages in SQLite on device

3. **Feed Personalization**
   - Weighted score for each article:
     ```
     score = 0.5 * freshness + 0.3 * category_interest + 0.2 * reporter_trust
     ```
   - Freshness: exponential decay based on age
   - Category interest: user reading history weights
   - Reporter trust: reporter approval rate

### 3.2 Search Architecture

```mermaid
graph LR
    A[Search Query] --> B[OpenSearch Query]
    B --> C[Results Ranked]
    C --> D[Hydrate with User Context]
    D --> E[Personalized Rankings]
    E --> F[Return 20 Results]
```

#### Search Index Schema
```json
{
  "article_id": "text",
  "headline": "text",
  "content": "text",
  "tags": "text",
  "reporter_name": "text",
  "category": "keyword",
  "district": "keyword",
  "published_at": "date",
  "view_count": "integer",
  "engagement_score": "float"
}
```

#### Query Examples
- **Text search**: `match_query on headline, content, tags`
- **Location search**: `geo_distance filter on location`
- **Recent news**: `range query on published_at`
- **Popular content**: `sort by view_count desc`

### 3.3 Notification Delivery

```mermaid
graph TD
    A[Event occurs] --> B[NestJS Service]
    B --> C{Topic based routing}
    C --> D[User has topic?]
    D -->|Yes| E[Personalise + Queue]
    D -->|No| F[Skip]
    E --> G[BullMQ Processor]
    G --> H[Select delivery method]
    H --> I[Call Provider]
    I --> J[Log delivery]
    J --> K[Update analytics]
```

---

## 4. Application Architecture

### 4.1 Mobile App Architecture (Flutter)

```mermaid
graph TB
    subgraph Flutter App
        A[Main] --> B[Router]
        B --> C[Home Feed Screen]
        B --> D[Article Detail Screen]
        B --> E[Search Screen]
        B --> F[Profile Screen]
        
        C --> G[Feed ViewModel]
        D --> H[Article ViewModel]
        E --> I[Search ViewModel]
        F --> J[Profile ViewModel]
        
        G --> K[Article Repository]
        H --> K
        I --> L[Search Repository]
        J --> M[User Repository]
        
        K --> N[API Client]
        L --> N
        M --> N
        
        N --> O[Http + JWT]
        P[Local Cache] --> K
        P --> L
        P --> M
    end
    
    subgraph Backend
        O --> Q[NestJS API]
        Q --> R[PostgreSQL]
        Q --> S[Redis]
        Q --> T[OpenSearch]
    end
```

### 4.2 Backend Architecture (NestJS)

```mermaid
graph TD
    subgraph NestJS Backend
        A[NestJS Main] --> B[Auth Module]
        A --> C[Articles Module]
        A --> D[Search Module]
        A --> E[Notifications Module]
        A --> F[Users Module]
        A --> G[Reporters Module]
        A --> H[Media Module]
        
        B --> I[JWT Strategy]
        B --> J[Refresh Token Strategy]
        B --> K[Rate Limiter]
        
        C --> L[Article Service]
        C --> M[Article Controller]
        C --> N[Article Repository]
        
        D --> O[Search Service]
        D --> P[Search Controller]
        D --> Q[OpenSearch Client]
        
        E --> R[Notification Service]
        E --> S[Notification Controller]
        E --> T[BullMQ Queue]
        
        F --> U[UserService]
        F --> V[UserController]
        
        G --> W[Reporter Service]
        G --> X[Reporter Controller]
        
        H --> Y[Media Service]
        H --> Z[Media Controller]
        H --> AA[Cloudflare R2]
        
        N --> BB[PostgreSQL]
        Q --> CC[OpenSearch]
        T --> DD[Redis]
        AA --> EE[Cloudflare R2]
    end
```

---

## 5. Folder Structure

### 5.1 Root Project Structure

```
way2news/
├── apps/
│   ├── user-mobile/          # Flutter user app
│   ├── reporter-mobile/      # Flutter reporter app
│   ├── admin-dashboard/      # React admin panel
│   └── editor-dashboard/     # React editor panel
├── packages/
│   ├── backend/              # NestJS backend
│   │   ├── src/
│   │   │   ├── modules/
│   │   │   │   ├── auth/
│   │   │   │   ├── articles/
│   │   │   │   ├── categories/
│   │   │   │   ├── districts/
│   │   │   │   ├── notifications/
│   │   │   │   ├── reporters/
│   │   │   │   ├── search/
│   │   │   │   ├── users/
│   │   │   │   └── media/
│   │   │   ├── services/
│   │   │   ├── entities/
│   │   │   ├── dtos/
│   │   │   ├── interceptors/
│   │   │   └── utils/
│   │   ├── test/
│   │   └── migrations/
│   ├── ai-models/            # Ollama model configs
│   └── shared/               # Shared types, utilities
├── docs/                     # Documentation
│   ├── phase1-prd.md
│   ├── phase2-ia.md
│   ├── phase3-user-flows.md
│   ├── phase4-ux-wireframes.md
│   └── ...
├── infra/                    # Infrastructure as Code
│   ├── docker/
│   ├── k8s/
│   └── terraform/
├── scripts/                  # Deployment & build scripts
└── test/                     # End-to-end tests
```

### 5.2 Mobile App Structure (Flutter)

```
user-mobile/
├── lib/
│   ├── core/                 # Core app setup
│   │   ├── app.dart
│   │   ├── router.dart
│   │   ├── themes.dart
│   │   └── services/
│   ├── features/             # Feature modules
│   │   ├── home/            # Home feed
│   │   │   ├── data/
│   │   │   │   ├── models/article.dart
│   │   │   │   ├── repositories/feed_repository.dart
│   │   │   │   └── datasources/feed_api_client.dart
│   │   │   ├── domain/
│   │   │   │   └── usecases/
│   │   │   └── presentation/
│   │   │       ├── widgets/
│   │   │       └── screens/
│   │   ├── article/         # Article reader
│   │   ├── search/          # Search screen
│   │   ├── profile/         # User profile
│   │   └── settings/        # Settings
│   ├── shared/              # Shared widgets
│   │   ├── widgets/
│   │   │   ├── article_card.dart
│   │   │   ├── category_tab.dart
│   │   │   └── loading_skeleton.dart
│   │   └── constants/
│   └── utils/               # Helpers
└── assets/                   # Images, fonts, L10n
```

### 5.3 Backend Module Structure

```typescript
// Each module follows the same pattern
modules/
├── articles/
│   ├── articles.controller.ts
│   ├── articles.service.ts
│   ├── articles.module.ts
│   ├── dto/
│   │   ├── create-article.dto.ts
│   │   ├── update-article.dto.ts
│   │   └── article-response.dto.ts
│   ├── entities/
│   │   └── article.entity.ts
│   ├── repositories/
│   │   └── articles.repository.ts
│   └── usecases/
│       ├── create-article.usecase.ts
│       ├── update-article.usecase.ts
│       └── get-article.usecase.ts
```

---

## 6. System Integration Points

### 6.1 External Services

| Service | Integration Pattern | Purpose |
|---|---|---|
| Cloudflare R2 | S3-compatible SDK | Media storage |
| OpenSearch | REST API | Search indexing |
| Ollama | HTTP API | AI inference |
| BullMQ | Redis message bus | Async processing |
| Push Notifications | FCM/APNs SDK | Mobile notifications |
| SMS Provider | REST API | SMS fallback |

### 6.2 Internal Event Streams

```typescript
// Event structure
interface PlatformEvent {
  id: UUID;
  type: string;
  data: Record<string, any>;
  timestamp: DateTime;
  source: string; // service name
}

// Key events
- 'article.created'
- 'article.published'
- 'media.uploaded'
- 'user.login'
- 'comment.added'
- 'notification.delivered'
```

---

*End of Phase 2 — next: Phase 3 User Flows*