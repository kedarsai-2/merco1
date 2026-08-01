# Docker Deployment

## API Gateway Route Map

The nginx API gateway (`localhost:8081`) routes requests to backend services as follows:

### Service Endpoints

| Path | Service | Description | Auth Required |
|------|---------|-------------|---------------|
| `/v1/auth/token` | auth-service | JWT token exchange | No |
| `/v1/auth/*` | user-service | Authentication (OTP, etc.) | No |
| `/v1/users/*` | user-service | User management, history, bookmarks | JWT |
| `/v1/articles` | content-service | CRUD operations on articles | JWT (POST/PATCH) |
| `/v1/categories` | content-service | News categories | No |
| `/v1/districts` | content-service | Location districts | No |
| `/v1/search` | content-service | Article search | No |
| `/v1/feed` | feed-service | Personalized article feed | JWT |
| `/v1/notifications` | notification-service | Push notifications | JWT |
| `/v1/analytics` | analytics-service | Usage analytics | JWT |
| `/v1/monetization/*` | monetization-service | Subscription management (alias route) | JWT |
| `/v1/plans` | monetization-service | Available subscription plans | JWT |
| `/v1/subscriptions` | monetization-service | User subscriptions | JWT |
| `/v1/payments` | monetization-service | Payment processing | JWT |
| `/v1/ws` | notification-service | WebSocket for real-time updates | JWT (upgrade) |

### Service Ports (Internal)

| Service | Internal Port | External Port |
|---------|--------------|---------------|
| auth-service | 3000 | 3000 |
| user-service | 3001 | 3001 |
| content-service | 3002 | 3002 |
| feed-service | 3003 | 3003 |
| notification-service | 3004 | 3004 |
| analytics-service | 3005 | 3005 |
| monetization-service | 3006 | 3006 |
| api-gateway | 8080 | 8081 |

### Health Checks

Services expose health endpoints at:
- `http://localhost:3000/v1/health` (auth-service)
- `http://localhost:3001/health` (user-service)
- `http://localhost:3002/v1/health` (content-service)
- `http://localhost:3003/v1/health` (feed-service)
- `http://localhost:3004/v1/health` (notification-service)
- `http://localhost:3005/v1/health` (analytics-service)
- `http://localhost:3006/v1/health` (monetization-service)
- `http://localhost:8081/v1/health` (api-gateway)

## Deployment Commands

### Guest Stack (Public Content Only)
```bash
# Start services with guest configuration
npm run docker:redeploy:guest

# Verify all services are running
npm run verify:frontend
```

### Full Stack (All Services)
```bash
# Start all services
docker-compose -f docker-compose.prod.yml up -d

# Check service health
docker-compose -f docker-compose.prod.yml ps
```

### Development
```bash
# Start with hot reload
npm run dev

# Run specific service
cd services/auth-service && npm run start:dev
```

## Environment Variables

See `.env.example` for required environment variables. Key variables include:
- `JWT_SECRET` - JWT signing secret
- `CORS_ORIGIN` - Allowed origins for CORS
- `POSTGRES_*` - Database configuration
- `OTP_TEST_MODE` - Enable test OTP mode

## WebSocket Configuration

The gateway supports WebSocket connections at `/v1/ws` for real-time notifications. Currently a stub, ready for future breaking news implementation.

## Security Notes

- All JWT-protected routes require valid Authorization header
- CORS is configured for specific origins
- Rate limiting is enabled on all services
- Health checks are configured for service dependencies