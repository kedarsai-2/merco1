# Way2News Production Readiness Baseline

This document captures what is now production-hardened in the current implementation and what still must be completed before a real launch.

## Implemented Baseline

- Security middleware enabled across all services:
  - `helmet`
  - strict validation pipes with whitelist and non-whitelisted field rejection
- CORS support enabled across all services using `CORS_ORIGIN`.
- Graceful shutdown hooks enabled (`app.enableShutdownHooks()`).
- Service ports externalized with environment variables.
- Auto migration is now opt-in (`*_AUTO_MIGRATE=true` only), which is safer for production.
- Dockerfiles added for all services.
- `docker-compose.prod.yml` added for containerized runtime with PostgreSQL health checks.

## Services Covered

- `user-service`
- `content-service`
- `feed-service`
- `notification-service`
- `analytics-service`
- `monetization-service`

## Required Before Go-Live

1. **Authentication/Authorization**
   - Integrate Keycloak or equivalent.
   - Enforce JWT validation on every protected endpoint.
   - Add role-based authorization checks.

2. **Database Migrations**
   - Replace auto-init table logic with versioned migration tooling.
   - Add migration CI checks and rollback strategy.

3. **Secrets Management**
   - Move all secrets to Vault/AWS Secrets Manager/GCP Secret Manager.
   - Remove inline/default credentials.

4. **Observability**
   - Add structured JSON logging with correlation IDs.
   - Add Prometheus metrics and `/metrics` scraping.
   - Add distributed tracing (OpenTelemetry).

5. **Resilience**
   - Add retries, timeouts, and circuit breakers for inter-service calls.
   - Add dead-letter queues for async event failures.

6. **Event Infrastructure**
   - Replace event publisher stubs with real Kafka producers/consumers.
   - Add schema validation (Avro/JSON Schema) and compatibility checks.

7. **Testing**
   - Add unit test coverage thresholds.
   - Add integration tests per service.
   - Add end-to-end API smoke suite for CI.

8. **Security & Compliance**
   - Add rate limiting and abuse protection.
   - Add dependency and container vulnerability scanning.
   - Add audit logging and PII data handling controls.

## Deployment Notes

- Use `.env.example` as the source template for runtime configuration.
- Keep `*_AUTO_MIGRATE=false` in production.
- Run migrations in a controlled pre-deploy step before starting services.
