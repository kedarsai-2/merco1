# Observability Runbook

## Purpose

This runbook provides a production-like bootstrap for metrics and alerting using Prometheus, Grafana, and Alertmanager.

## Included Artifacts

- `docker-compose.observability.yml`
- `deployments/observability/prometheus/prometheus.yml`
- `deployments/observability/prometheus/rules/way2news-alerts.yml`
- `deployments/observability/alertmanager/alertmanager.yml`
- `deployments/observability/grafana/provisioning/*`

## Local Bootstrap

1. Start application stack:

```bash
npm run docker:up
```

2. Start observability stack:

```bash
npm run observability:up
```

3. Validate endpoints:

```bash
curl -f http://localhost:9090/-/healthy
curl -f http://localhost:9093/-/healthy
curl -f http://localhost:3007/api/health
```

## Access

- Prometheus: `http://localhost:9090`
- Alertmanager: `http://localhost:9093`
- Grafana: `http://localhost:3007` (`admin` / `admin`)

## Metrics Targets

Prometheus scrapes:

- `auth-service:3000/v1/metrics`
- `user-service:3001/v1/metrics`
- `content-service:3002/v1/metrics`
- `feed-service:3003/v1/metrics`
- `notification-service:3004/v1/metrics`
- `analytics-service:3005/v1/metrics`
- `monetization-service:3006/v1/metrics`

## Alerting

Baseline alerts included:

- `Way2NewsServiceDown`: service scrape failures for 2 minutes
- `Way2NewsHighErrorRate`: 5xx ratio above 5% for 10 minutes

Replace Alertmanager receiver `default-log` with Slack/PagerDuty/webhook destination before production.

## Logging Guidance

- Keep JSON log format enabled in all services.
- Preserve `X-Request-ID` correlation id propagation.
- Forward container stdout/stderr to centralized logging (Loki/ELK/OpenSearch).
- Add retention/PII redaction policy in log pipeline before production.
