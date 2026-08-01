# Phase 9 — REST API Design
## Way2News Platform — NestJS RESTful API

---

## 1. API Style Guide

### 1.1 RESTful Conventions

| Aspect | Convention |
|---|---|
| Base URL | `https://api.way2news.app/v1` |
| Authentication | Bearer token in `Authorization` header |
| Response format | JSON with envelope |
| Error format | `{"success": false, "error": {...}}` |
| Versioning | URL path (/v1/) |
| Date format | ISO 8601 (`YYYY-MM-DDTHH:mm:ssZ`) |
| Pagination | Cursor-based for feeds, offset for admin |
| Status codes | 200, 201, 204 for success; 400 for client error; 500 for server error |
| Rate limiting | 100 requests/min per IP token |

### 1.2 Response Envelope

```json
// Success
{
  "success": true,
  "data": {
    // actual response
  },
  "meta": {
    "timestamp": "2026-01-01T12:00:00Z",
    "requestId": "req_abc123"
  }
}

// Error
{
  "success": false,
  "error": {
    "code": "ARTICLE_NOT_FOUND",
    "message": "Article with id 123 not found",
    "details": {
      "articleId": 123
    },
    "field": "articleId"
  },
  "meta": {
    "timestamp": "2026-01-01T12:00:00Z",
    "requestId": "req_def456"
  }
}
```

---

## 2. Authentication Endpoints

### 2.1 Send OTP

```http
POST /v1/auth/otp/send
Content-Type: application/json

{
  "phone_number": "+919012345678"
}

Response (202 Accepted):
{
  "success": true,
  "data": {
    "message": "OTP sent successfully"
  },
  "meta": {
    "ttl": 300, // seconds
    "attempts_remaining": 3
  }
}
```

### 2.2 Verify OTP

```http
POST /v1/auth/otp/verify
Content-Type: application/json

{
  "phone_number": "+919012345678",
  "otp": "123456"
}

Response (200 OK):
{
  "success": true,
  "data": {
    "access_token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...",
    "refresh_token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...",
    "expires_in": 900, // seconds
    "user": {
      "id": "550e8400-e29b-41d4-a716-446655440000",
      "phone_number": "+919012345678",
      "language": "te",
      "district_id": "550e8400-e29b-41d4-a716-446655440001"
    }
  }
}
```

### 2.3 Refresh Token

```http
POST /v1/auth/refresh
Authorization: Bearer <refresh_token>

Response (200 OK):
{
  "success": true,
  "data": {
    "access_token": "new_access_token",
    "refresh_token": "new_refresh_token",
    "expires_in": 900
  }
}
```

---

## 3. User Endpoints

### 3.1 Get User Profile

```http
GET /v1/users/me
Authorization: Bearer <access_token>

Response (200 OK):
{
  "success": true,
  "data": {
    "id": "550e8400-e29b-41d4-a716-446655440000",
    "phone_number": "+919012345678",
    "language": "te",
    "district": {
      "id": "550e8400-e29b-41d4-a716-446655440001",
      "name": "Guntur"
    },
    "preferences": {
      "categories": ["politics", "sports"],
      "notification_topics": ["breaking"]
    },
    "stats": {
      "articles_read": 127,
      "bookmarks": 5,
      "comments": 12
    },
    "created_at": "2026-01-01T00:00:00Z"
  }
}
```

### 3.2 Update User Preferences

```http
PUT /v1/users/me/preferences
Authorization: Bearer <access_token>
Content-Type: application/json

{
  "language": "ta",
  "categories": ["politics", "business"],
  "notification_topics": ["breaking", "weather"],
  "dark_mode": true
}

Response (200 OK):
{
  "success": true,
  "data": {
    "message": "Preferences updated successfully"
  }
}
```

### 3.3 Get Reading History

```http
GET /v1/users/me/history?limit=20&offset=0
Authorization: Bearer <access_token>

Response (200 OK):
{
  "success": true,
  "data": {
    "articles": [
      {
        "id": "550e8400-e29b-41d4-a716-446655440002",
        "headline": "Breaking news...",
        "view_count": 1,
        "time_spent": 245, // seconds
        "read_at": "2026-01-01T12:00:00Z"
      }
    ],
    "total": 127,
    "page": 1,
    "has_more": true
  }
}
```

---

## 4. Article Endpoints

### 4.1 Get Feed

```http
GET /v1/feed?category=politics&district=550e8400-e29b-41d4-a716-446655440001&limit=20&cursor=eyJ0aW1lIjogIjIwMjYwMDEwMTAwMDAwMCIsICJ0aW1lc3RhbXAiOiAiMjAyNjAxMDAxMzAwMDAwMCJ9
Authorization: Bearer <access_token>

Response (200 OK):
{
  "success": true,
  "data": {
    "articles": [
      {
        "id": "550e8400-e29b-41d4-a716-446655440003",
        "headline": "State Govt announces new irrigation policy",
        "summary": "Cabinet approves ₹500 Cr for modernisation...",
        "category": {
          "id": "550e8400-e29b-41d4-a716-446655440004",
          "name": "Politics",
          "slug": "politics"
        },
        "media": [
          {
            "type": "image",
            "url": "https://cdn.way2news.app/articles/123.jpg",
            "width": 800,
            "height": 450
          }
        ],
        "reporter": {
          "id": "550e8400-e29b-41d4-a716-446655440005",
          "name": "Ram Kumar",
          "avatar_url": "https://cdn.way2news.app/reporters/rk.png"
        },
        "published_at": "2026-01-01T11:45:00Z",
        "read_time": 3,
        "is_bookmarked": false,
        "is_verified": true
      }
    ],
    "next_cursor": "eyJ0aW1lIjogIjIwMjYwMTEwMTAwMDAwMCIsICJ0aW1lc3RhbXAiOiAiMjAyNjAxMDEwMTAwMDAwMCJ9",
    "has_more": true
  }
}
```

### 4.2 Get Article

```http
GET /v1/articles/550e8400-e29b-41d4-a716-446655440003
Authorization: Bearer <access_token>

Response (200 OK):
{
  "success": true,
  "data": {
    "id": "550e8400-e29b-41d4-a716-446655440003",
    "headline": "State Govt announces new irrigation policy",
    "summary": "Cabinet approves ₹500 Cr for modernisation...",
    "content": "Full article content...",
    "language": "te",
    "published_at": "2026-01-01T11:45:00Z",
    "estimated_read_time": 5,
    "reporter": {
      "id": "550e8400-e29b-41d4-a716-446655440005",
      "name": "Ram Kumar",
      "bio": "Political Correspondent",
      "avatar_url": "https://cdn.way2news.app/reporters/rk.png"
    },
    "category": {...},
    "district": {...},
    "media": [...],
    "tags": ["irrigation", "government", "budget"],
    "related_articles": [
      // Similar structure as feed article
    ],
    "engagement": {
      "views": 245,
      "likes": 12,
      "comments": 5,
      "shares": 3
    },
    "is_bookmarked": true
  }
}
```

### 4.3 Track Article View

```http
POST /v1/articles/550e8400-e29b-41d4-a716-446655440003/views
Authorization: Bearer <access_token>
Content-Type: application/json

{
  "session_id": "session_abc123",
  "time_spent": 120,
  "scroll_depth": 75.0
}

Response (201 Created):
{
  "success": true,
  "data": {
    "message": "View tracked successfully"
  }
}
```

### 4.4 Create Article (Reporter Only)

```http
POST /v1/articles
Authorization: Bearer <access_token>  # reporter's token
Content-Type: multipart/form-data

Fields:
- headline: "New bridge construction update"
- summary: "Vijayawada port starts Phase II"
- content: "Detailed content in markdown..."
- district_id: "550e8400-e29b-41d4-a716-446655440001"
- category_id: "550e8400-e29b-41d4-a716-446655440005"
- media: [file1, file2, ...]
- auto_translate: false  # optional

Response (201 Created):
{
  "success": true,
  "data": {
    "article": {
      "id": "550e8400-e29b-41d4-a716-446655440006",
      "headline": "New bridge construction update",
      "status": "pending",
      "created_at": "2026-01-01T12:00:00Z",
      "media": [
        {
          "id": "550e8400-e29b-41d4-a716-446655440007",
          "type": "image",
          "url": "https://cdn.way2news.app/articles/456.jpg",
          "caption": "Construction site view"
        }
      ],
      "ai_results": {
        "grammar_score": 85,
        "suggestions": [
          {
            "text": "modernization",
            "suggestion": "modernisation (British spelling)",
            "original": "modernization"
          }
        ],
        "tags": ["bridge", "construction", "vijayawada"]
      }
    }
  }
}
```

---

## 5. Search Endpoints

### 5.1 Search Articles

```http
GET /v1/search?q=irrigation+policy&district=guntur&category=politics&limit=20
Authorization: Bearer <access_token>

Response (200 OK):
{
  "success": true,
  "data": {
    "query": "irrigation policy",
    "results": [
      {
        "id": "550e8400-e29b-41d4-a716-446655440003",
        "headline": "State irrigation policy announcement",
        "content": "Search snippet with matched terms highlighted...",
        "relevance_score": 0.95,
        "category": {...},
        "published_at": "2026-01-01T11:45:00Z"
      }
    ],
    "total": 15,
    "facets": {
      "categories": {
        "politics": 10,
        "business": 5
      },
      "districts": {
        "guntur": 8,
        "krishna": 7
      }
    }
  }
}
```

### 5.2 Get Search Suggestions

```http
GET /v1/search/suggestions?q=guntur&limit=5
Authorization: Bearer <access_token>

Response (200 OK):
{
  "success": true,
  "data": {
    "suggestions": [
      {
        "text": "Guntur politics",
        "type": "category_search",
        "article_count": 124
      },
      {
        "text": "Guntur weather",
        "type": "category_search",
        "article_count": 45
      }
    ]
  }
}
```

---

## 6. Notifications Endpoints

### 6.1 Subscribe to Topics

```http
POST /v1/notifications/subscribe
Authorization: Bearer <access_token>
Content-Type: application/json

{
  "topics": [
    {
      "topic_type": "breaking",
      "topic_value": "breaking"
    },
    {
      "topic_type": "category",
      "topic_value": "politics"
    }
  ]
}

Response (201 Created):
{
  "success": true,
  "data": {
    "subscribed": 2,
    "already_subscribed": 0
  }
}
```

### 6.2 Get Unread Notifications

```http
GET /v1/notifications?limit=20&filter=unread
Authorization: Bearer <access_token>

Response (200 OK):
{
  "success": true,
  "data": {
    "notifications": [
      {
        "id": "550e8400-e29b-41d4-a716-446655440008",
        "type": "breaking",
        "title": "Breaking: Court verdict on irrigation case",
        "body": "The High Court announced its decision...",
        "deep_link": "/articles/123",
        "created_at": "2026-01-01T12:00:00Z",
        "priority": "high"
      }
    ],
    "unread_count": 5
  }
}
```

### 6.3 Mark Notification as Read

```http
POST /v1/notifications/550e8400-e29b-41d4-a716-446655440008/read
Authorization: Bearer <access_token>

Response (200 OK):
{
  "success": true,
  "data": {
    "message": "Notification marked as read"
  }
}
```

---

## 7. Engagement Endpoints

### 7.1 Bookmark Article

```http
POST /v1/articles/550e8400-e29b-41d4-a716-446655440003/bookmarks
Authorization: Bearer <access_token>

Response (201 Created):
{
  "success": true,
  "data": {
    "article_id": "550e8400-e29b-41d4-a716-446655440003",
    "bookmarked_at": "2026-01-01T12:00:00Z"
  }
}
```

### 7.2 Get Bookmarks

```http
GET /v1/bookmarks?limit=20&sort=recent
Authorization: Bearer <access_token>

Response (200 OK):
{
  "success": true,
  "data": {
    "bookmarks": [
      {
        "id": "550e8400-e29b-41d4-a716-446655440003",
        "article": {
          // Article object without full content
        },
        "bookmarked_at": "2026-01-01T12:00:00Z"
      }
    ],
    "total": 15
  }
}
```

### 7.3 Add Comment

```http
POST /v1/articles/550e8400-e29b-41d4-a716-446655440003/comments
Authorization: Bearer <access_token>
Content-Type: application/json

{
  "body": "Great article! But I think there's more to this story...",
  "parent_id": null
}

Response (201 Created):
{
  "success": true,
  "data": {
    "comment": {
      "id": "550e8400-e29b-41d4-a716-446655440009",
      "body": "Great article! But I think there's more...",
      "created_at": "2026-01-01T12:00:00Z",
      "author": {
        "id": "550e8400-e29b-41d4-a716-446655440010",
        "name": "Sita Devi"
      },
      "replies": []
    }
  }
}
```

---

## 8. Admin/Editor Endpoints

### 8.1 Get Review Queue

```http
GET /v1/admin/review-queue?status=pending&limit=50
Authorization: Bearer <access_token>  # editor's token
Content-Type: application/json

Response (200 OK):
{
  "success": true,
  "data": {
    "articles": [
      {
        "id": "550e8400-e29b-41d4-a716-446655440006",
        "headline": "New bridge construction update",
        "summary": "Vijayawada port Phase II begins...",
        "reporter": {
          "name": "Lakshmi",
          "approval_rate": 92.5
        },
        "submitted_at": "2026-01-01T11:30:00Z",
        "ai_quality_score": 87,
        "media_count": 3,
        "category": {
          "name": "Infrastructure"
        }
      }
    ],
    "total": 15,
    "avg_review_time": "12 minutes"
  }
}
```

### 8.2 Approve Article

```http
POST /v1/admin/articles/550e8400-e29b-41d4-a716-446655440006/approve
Authorization: Bearer <access_token>  # editor's token
Content-Type: application/json

{
  "publish_immediately": true,
  "editor_notes": "Good coverage, just add photo credits"
}

Response (200 OK):
{
  "success": true,
  "data": {
    "article": {
      "id": "550e8400-e29b-41d4-a716-446655440006",
      "status": "published",
      "published_at": "2026-01-01T12:00:00Z",
      "editor_notes": "Good coverage, just add photo credits"
    }
  }
}
```

### 8.3 Schedule Article

```http
POST /v1/admin/articles/550e8400-e29b-41d4-a716-446655440006/schedule
Authorization: Bearer <access_token>
Content-Type: application/json

{
  "scheduled_at": "2026-01-02T08:00:00Z",
  "priority": "normal"
}

Response (200 OK):
{
  "success": true,
  "data": {
    "message": "Article scheduled for publishing",
    "scheduled_at": "2026-01-02T08:00:00Z"
  }
}
```

---

## 9. Analytics Endpoints

### 9.1 Get Daily Metrics

```http
GET /v1/analytics/daily?date_from=2026-01-01&date_to=2026-01-07
Authorization: Bearer <access_token>

Response (200 OK):
{
  "success": true,
  "data": {
    "metrics": [
      {
        "date": "2026-01-01",
        "articles_published": 45,
        "total_views": 12500,
        "new_users": 234,
        "active_reporters": 12,
        "avg_session_duration": 8.5
      }
    ],
    "totals": {
      "articles_published": 315,
      "total_views": 87500,
      "new_users": 1567
    }
  }
}
```

### 9.2 Get Reporter Performance

```http
GET /v1/analytics/reporters?district=guntur&period=month
Authorization: Bearer <access_token>

Response (200 OK):
{
  "success": true,
  "data": {
    "reporters": [
      {
        "id": "550e8400-e29b-41d4-a716-446655440005",
        "name": "Ram Kumar",
        "articles_published": 18,
        "total_views": 8750,
        "avg_quality_score": 89,
        "earnings": 3600
      }
    ]
  }
}
```

---

## 10. Rate Limiting

| Endpoint | Limit | Burst |
|---|---|---|
| /auth/* | 5/min | 2 |
| /articles/* | 200/min | 50 |
| /feed | 100/min | 30 |
| /search | 60/min | 20 |
| /notifications/* | 50/min | 15 |
| /admin/* | 20/min | 10 |

Rate limit headers:
- `X-RateLimit-Limit`: 100
- `X-RateLimit-Remaining`: 85
- `X-RateLimit-Reset`: 1701513635

---

*End of Phase 9 — next: Phase 10 Folder Structure*