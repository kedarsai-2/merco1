# Phase 1 — Product Requirements Document
## Way2News Regional News Platform

---

## 1. Executive Summary

Way2News is a production-grade regional news platform built to serve millions of users across multiple states and districts. It is architected as a modular monolith with a Flutter mobile frontend for both consumers and reporters, a NestJS TypeScript backend, and a React admin/editor dashboard. The platform prioritises regional language-first content, one-hand mobile operation, and AI-assisted workflows that reduce the time from field event to published article.

The platform will launch with English and two regional languages, expand to five within 18 months, and operate at 99.95% uptime serving 200 ms API p95s via Redis caching and OpenSearch indexing.

---

## 2. Vision & Mission

**Vision** — To become the most trusted source of regional news, empowering local journalists and keeping every community informed.

**Mission** — Deliver fast, accurate, hyper-local news at the speed of modern life; lower the barrier for local reporters to publish; build reader trust through transparent sourcing and AI-augmented quality checks.

**Product Pillars**

| Pillar | Description |
|---|---|
| Speed | Publish-to-feed in under 60 seconds after editor approval |
| Trust | AI-assisted fact-checking, mandatory human editor gate |
| Access | One-hand mobile-first design in 5+ regional languages |
| Voice | Every district, every category, every community represented |

---

## 3. Target Audience

### Personas

**Reader — Ramesh, 34, commuter in Guntur**
Reads news on the morning bus in Telugu. Wants brief headlines, district alerts, and sports scores. Skims 15 articles per session. Values speed and language.

**Reporter — Lakshmi, 27, stringer in Vijayawada**
Covers local government and agriculture. Files stories from the field via mobile. Needs offline drafts, voice notes, and photo uploads. Wants earnings visibility and assignment board.

**Editor — Suresh, 38, desk editor in Vijayawada**
Reviews 80–100 submissions per day. Needs bulk approve/reject, image cropping, schedule publishing, and override trending. Needs analytics on desk performance.

**Admin — Priya, 32, platform admin in Hyderabad**
Manages reporters, editors, categories, districts, advertisements, and system settings. Needs audit trails, role management, and platform-wide analytics.

### Market Segments

| Segment | Size (TAM) | Priority |
|---|---|---|
| Regional news readers | 80 M+ | P0 |
| Citizen / stringer reporters | 2 M+ | P0 |
| Local media editors | 50 K+ | P1 |
| Government / NGO information consumers | N/A | P1 |

---

## 4. Business Objectives

| Objective | Metric | Target (Year 1) |
|---|---|---|
| User growth | MAU | 1 M |
| Reporter network | Active reporters | 2 000 |
| Content volume | Articles / day | 500+ |
| Engagement | Session duration | 15 min |
| Revenue | ARPU | ₹ 30 / month |
| Publisher | Breaking news in feed | < 60 s post-approval |
| Platform health | Uptime | 99.95 % |
| Quality | Editor first-pass approval | > 85 % |

---

## 5. Core Features Matrix

### 5.1 User Mobile App (Flutter)

| Feature | Priority | Notes |
|---|---|---|
| Home feed with infinite scroll | P0 | Skeleton loading, prefetch next page |
| Breaking news banner | P0 | Haptic feedback, dismissable |
| Sticky category tabs | P0 | 12 categories, thumb zone |
| Article page (hero image + full text) | P0 | TTS, font controls, translate |
| District & state news sections | P0 | Location-based filtering |
| Bookmarks / read later | P0 | Cross-device sync |
| Search | P0 | OpenSearch-backed, debounced |
| Like & share | P1 | Native share sheet |
| Comments | P1 | Nested replies, moderated |
| Text-to-speech | P1 | On-device TTS |
| Translation | P1 | AI-translated panel |
| Offline reading | P1 | SQLite cache of saved articles |
| Dark mode | P1 | System-preference aware |
| Language selection | P1 | App-level and per-article |
| Push notification opt-in | P0 | Granular topic subscriptions |
| Notification centre | P1 | In-app badge feed |
| User profile & settings | P1 | Avatar, bio, reading stats |

### 5.2 Reporter App (Flutter)

| Feature | Priority | Notes |
|---|---|---|
| Dashboard (assignments + stats) | P0 | Today's assignments, earnings |
| Article creation editor | P0 | Rich text, markdown support |
| Photo upload & gallery | P0 | Compress before upload, R2 storage |
| Video upload | P1 | Thumbnail generation |
| Voice recording | P1 | Transcribed by AI to draft |
| Location tagging | P1 | GPS auto + manual override |
| Offline drafts | P0 | Auto-save to local SQLite |
| AI grammar check | P0 | Ollama integration, inline suggestions |
| AI summary generation | P0 | Auto-generated on submit |
| AI tags & categories | P0 | Suggested on submit, editable |
| Publish queue | P1 | Track submission → approval → publish |
| Performance analytics | P1 | Views, engagement, earnings per article |
| Editor messaging | P2 | In-app chat with assigned editor |

### 5.3 Admin & Editor Dashboards (React + TailwindCSS)

| Feature | Priority | Role |
|---|---|---|
| Article moderation queue | P0 | Editor |
| Approve / reject / request changes | P0 | Editor |
| Image cropping tool | P0 | Editor |
| Schedule publishing | P1 | Editor |
| Priority / trending override | P1 | Editor |
| Send push notification | P1 | Editor |
| Reporter management | P0 | Admin |
| Editor management | P0 | Admin |
| User management | P1 | Admin |
| Category & district CRUD | P0 | Admin |
| Advertisement management | P1 | Admin |
| Analytics dashboard | P1 | Admin / Editor |
| Audit log viewer | P0 | Admin |
| System settings | P0 | Super Admin |

### 5.4 Notification Platform

| Feature | Priority | Notes |
|---|---|---|
| Breaking news push | P0 | Topic: `breaking` |
| District alerts | P0 | Topic: `district:{id}` |
| Category alerts | P0 | Topic: `category:{id}` |
| Scheduled notifications | P1 | Cron-driven via BullMQ |
| Delivery queues | P0 | Dead-letter queue, retry |
| Read status tracking | P1 | Per-user per-notification |
| Notification analytics | P1 | Delivery rate, CTR, opt-out |
| SMS fallback | P2 | Via provider interface |
| Email digest | P2 | Daily summary |
| In-app notification centre | P1 | Badge count, pull-to-refresh |

---

## 6. Non-Functional Requirements

### 6.1 Performance

| Metric | Target |
|---|---|
| API p95 response time | < 200 ms |
| Cold app start | < 2 s |
| Feed first paint | < 1.5 s |
| Search query response | < 500 ms |
| Image load (cached) | < 500 ms |
| Uptime SLA | 99.95 % |
| Search availability | 99.9 % |

### 6.2 Security

| Requirement | Implementation |
|---|---|
| Authentication | Custom JWT + refresh token |
| Authorisation | RBAC per endpoint |
| Password storage | bcrypt cost 12 |
| JWT access TTL | 15 min |
| JWT refresh TTL | 7 days |
| Rate limiting | 100 req/min per IP |
| Audit logging | Every mutation event |
| Data at rest | AES-256 for media metadata |
| CORS | Scoped to app origins |

### 6.3 Scalability

| Layer | Strategy |
|---|---|
| API | Stateless, horizontally scalable |
| Database | Read replicas, connection pooling |
| Cache | Redis cluster, key TTL per content type |
| Search | OpenSearch cluster, 3-node minimum |
| Media | Cloudflare R2 + CDN edge caching |
| Queue | BullMQ with Redis, partitioned by type |

### 6.4 Accessibility

- WCAG 2.1 AA minimum across all apps
- Screen reader labels on all interactive elements
- Minimum 44×44 dp touch targets
- High contrast mode support
- Font size scaling to 200 %

---

## 7. Notification Platform Specification

### 7.1 Architecture

```
Event Source (editor publish, breaking news, cron)
    │
    ▼
NotificationService (NestJS)
    │
    ├── TopicResolver ── resolves user subscription topics
    ├── PersonalisationEngine ── AI-ranked notification priority
    ├── DeliveryQueue ── BullMQ queue per channel
    │        │
    │        ├── PushProvider (FCM/APNs via interface)
    │        ├── SMSProvider (Twilio / local provider)
    │        ├── EmailProvider (SendGrid / SES)
    │        └── InAppProvider ── writes to notification table
    │
    ▼
NotificationAnalytics ── delivery logs, CTR, opt-out
```

### 7.2 Notification Types

| Type | Channel | Priority | TTL |
|---|---|---|---|
| Breaking news | Push + SMS | Critical | 5 min |
| District alert | Push | High | 1 h |
| Category digest | Push | Normal | 4 h |
| Daily summary | Email | Low | 24 h |
| Editor assignment | Push + In-app | High | 30 min |

### 7.3 Data Model

```sql
notifications           -- notification records
notification_topics     -- user topic subscriptions
notification_deliveries -- per-channel delivery log
notification_reads      -- per-user read state
```

### 7.4 Provider Interface

```typescript
interface NotificationProvider {
  send(recipient: string, payload: NotificationPayload): Promise<DeliveryResult>;
  getDeliveryStatus(id: string): Promise<DeliveryStatus>;
}
```

Implementations: `FcmPushProvider`, `ApnsPushProvider`, `TwilioSmsProvider`, `SendGridEmailProvider`.

---

## 8. Reporter Workflow

```
Reporter opens Reporter App
    │
    ▼
[AI] Pre-fill headline & location from last report
    │
    ▼
Add headline / select assignment → Auto-complete
    │
    ▼
Write article body (rich text / markdown)
    │
    ├── Upload photos/videos/audio → compress → R2
    │
    ▼
[AI] Grammar check (Ollama  8B)
    │
    ▼
[AI] Generate summary (≤ 60 words)
    │
    ▼
[AI] Generate tags (5–10 keywords)
    │
    ▼
[AI] Suggest categories (ranked)
    │
    ▼
Submit → status: pending_editor_review
    │
    ▼
Editor reviews in Admin Dashboard
    ├── Approve → status: approved → publish_at → status: published
    ├── Reject → status: rejected → reason → reporter notified
    └── Request changes → status: changes_requested → reporter notified
    │
    ▼
[on publish]
    ├── Feed refresh trigger
    ├── Search index update (OpenSearch)
    ├── Notification broadcast to subscribers
    └── Analytics event logged
```

---

*End of Phase 1 — next: Phase 2 Information Architecture*