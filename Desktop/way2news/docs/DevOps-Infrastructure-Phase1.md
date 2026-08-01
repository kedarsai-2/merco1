# DevOps & Infrastructure Guide - Way2News Phase 1

## Document Version
- **Version**: 1.0
- **Date**: July 6, 2026
- **Status**: Draft
- **Author**: Staff DevOps Engineer
- **Reviewers**: CTO, Principal Software Architect

---

## 1. Infrastructure Overview

### Cloud Architecture

```
┌────────────────────────────────────────────────────────────────┐
│                         CLOUD PROVIDER                           │
│                    (AWS or GCP)                                  │
├────────────────────────────────────────────────────────────────┤
│                                                                  │
│  ┌─────────────────────────────────────────────────────────┐   │
│  │                    NETWORKING LAYER                       │   │
│  │  ┌─────────────┐  ┌─────────────┐  ┌─────────────┐   │   │
│  │  │ CloudFront  │  │ WAF/DDoS    │  │   Route 53  │   │   │
│  │  │   (CDN)     │  │  Protection │  │  (DNS)      │   │   │
│  │  └─────────────┘  └─────────────┘  └─────────────┘   │   │
│  └─────────────────────────────────────────────────────────┘   │
│                              │                                   │
│  ┌─────────────────────────────────────────────────────────┐   │
│  │                    COMPUTE LAYER                          │   │
│  │  ┌─────────────┐  ┌─────────────┐  ┌─────────────┐   │   │
│  │  │ API Gateway │  │  Load       │  │   Server    │   │   │
│  │  │  (Kong)     │  │  Balancer   │  │ Functions   │   │   │
│  │  └─────────────┘  └─────────────┘  └─────────────┘   │   │
│  │  ┌─────────────────────────────────────────────────┐   │   │
│  │  │      Kubernetes Cluster (EKS/GKE)                 │   │   │
│  │  │  ┌────────┐ ┌────────┐ ┌────────┐ ┌────────┐   │   │   │
│  │  │  │ Auth   │ │ Feed   │ │Content │ │User    │   │   │   │
│  │  │  │Service │ │Service │ │Service │ │Service │   │   │   │
│  │  │  └────────┘ └────────┘ └────────┘ └────────┘   │   │   │
│  │  └─────────────────────────────────────────────────┘   │   │
│  └─────────────────────────────────────────────────────────┘   │
│                              │                                   │
│  ┌─────────────────────────────────────────────────────────┐   │
│  │                    DATA LAYER                             │   │
│  │  ┌─────────────┐  ┌─────────────┐  ┌─────────────┐   │   │
│  │  │PostgreSQL   │  │    Redis    │  │OpenSearch   │   │   │
│  │  │ (RDS/Cloud  │  │   (Elasti   │  │  (Managed)  │   │   │
│  │  │   SQL)      │  │    cache)   │  │             │   │   │
│  │  └─────────────┘  └─────────────┘  └─────────────┘   │   │
│  │  ┌─────────────┐  ┌─────────────┐  ┌─────────────┐   │   │
│  │  │ TimescaleDB │  │   S3/       │  │ClickHouse   │   │   │
│  │  │ (Analytics) │  │ CloudFront  │  │ (OLAP)      │   │   │
│  │  └─────────────┘  └─────────────┘  └─────────────┘   │   │
│  └─────────────────────────────────────────────────────────┘   │
│                              │                                   │
│  ┌─────────────────────────────────────────────────────────┐   │
│  │                  OBSERVABILITY LAYER                      │   │
│  │  ┌─────────────┐  ┌─────────────┐  ┌─────────────┐   │   │
│  │  │ Prometheus  │  │  Grafana    │  │   Jaeger    │   │   │
│  │  │  (Metrics)  │  │ (Dashboards)│  │  (Traces)   │   │   │
│  │  └─────────────┘  └─────────────┘  └─────────────┘   │   │
│  │  ┌─────────────┐  ┌─────────────┐                      │   │
│  │  │    ELK      │  │  PagerDuty  │                      │   │
│  │  │  (Logs)     │  │  (Alerts)   │                      │   │
│  │  └─────────────┘  └─────────────┘                      │   │
│  └─────────────────────────────────────────────────────────┘   │
│                                                                  │
└────────────────────────────────────────────────────────────────┘
```

---

## 2. Infrastructure as Code (Terraform)

### Project Structure
```
infrastructure/
├── environments/
│   ├── dev/
│   │   ├── main.tf
│   │   ├── variables.tf
│   │   ├── terraform.tfvars
│   │   └── outputs.tf
│   ├── staging/
│   └── production/
│       ├── us-east/
│       ├── us-west/
│       └── eu-west/
├── modules/
│   ├── networking/
│   │   ├── vpc.tf
│   │   ├── subnets.tf
│   │   ├── security-groups.tf
│   │   └── nat-gateways.tf
│   ├── kubernetes/
│   │   ├── eks-cluster.tf
│   │   ├── node-groups.tf
│   │   └── addons.tf
│   ├── databases/
│   │   ├── postgresql.tf
│   │   ├── redis.tf
│   │   └── opensearch.tf
│   ├── storage/
│   │   ├── s3.tf
│   │   └── cloudfront.tf
│   └── monitoring/
│       ├── prometheus.tf
│       ├── grafana.tf
│       └── alerts.tf
├── backend.tf        # Terraform state backend
└── versions.tf       # Provider versions
```

### Core Terraform Module (VPC)
```hcl
# modules/networking/vpc.tf
variable "environment" {
  type        = string
  description = "Environment name"
}

variable "vpc_cidr" {
  type        = string
  default     = "10.0.0.0/16"
  description = "CIDR block for VPC"
}

resource "aws_vpc" "main" {
  cidr_block           = var.vpc_cidr
  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = {
    Name        = "${var.environment}-vpc"
    Environment = var.environment
  }
}

resource "aws_internet_gateway" "main" {
  vpc_id = aws_vpc.main.id

  tags = {
    Name = "${var.environment}-igw"
  }
}

resource "aws_subnet" "public" {
  count                   = 2
  vpc_id                  = aws_vpc.main.id
  cidr_block              = "10.0.${count.index + 1}.0/24"
  availability_zone       = data.aws_availability_zones.available.names[count.index]
  map_public_ip_on_launch = true

  tags = {
    Name = "${var.environment}-public-${count.index + 1}"
    Type = "public"
  }
}

resource "aws_subnet" "private" {
  count             = 2
  vpc_id            = aws_vpc.main.id
  cidr_block        = "10.0.${count.index + 11}.0/24"
  availability_zone = data.aws_availability_zones.available.names[count.index]

  tags = {
    Name = "${var.environment}-private-${count.index + 1}"
    Type = "private"
  }
}
```

### State Management
```hcl
# backend.tf
terraform {
  backend "s3" {
    bucket         = "way2news-terraform-state"
    key            = "production/terraform.tfstate"
    region         = "us-east-1"
    dynamodb_table = "way2news-terraform-locks"
    encrypt        = true

    # Versioning enabled in S3 bucket
    versioning = true

    # Server-side encryption
    server_side_encryption_configuration {
      rule {
        apply_server_side_encryption_by_default {
          sse_algorithm = "AES256"
        }
      }
    }
  }

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
    kubernetes = {
      source  = "hashicorp/kubernetes"
      version = "~> 2.23"
    }
    helm = {
      source  = "hashicorp/helm"
      version = "~> 2.11"
    }
  }

  required_version = ">= 1.5.0"
}
```

---

## 3. Kubernetes Deployment

### Namespace Structure
```yaml
# k8s/namespaces.yaml
apiVersion: v1
kind: Namespace
metadata:
  name: way2news
  labels:
    name: way2news
    environment: production
---
apiVersion: v1
kind: Namespace
metadata:
  name: way2news-monitoring
  labels:
    name: way2news-monitoring
---
apiVersion: v1
kind: Namespace
metadata:
  name: way2news-ingress
  labels:
    name: way2news-ingress
```

### Deployment Example
```yaml
# k8s/deployments/auth-service.yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: auth-service
  namespace: way2news
  labels:
    app: auth-service
    version: v1
spec:
  replicas: 3
  strategy:
    type: RollingUpdate
    rollingUpdate:
      maxSurge: 1
      maxUnavailable: 0
  selector:
    matchLabels:
      app: auth-service
  template:
    metadata:
      labels:
        app: auth-service
        version: v1
      annotations:
        prometheus.io/scrape: "true"
        prometheus.io/port: "3000"
        prometheus.io/path: "/metrics"
    spec:
      serviceAccountName: auth-service
      securityContext:
        runAsNonRoot: true
        runAsUser: 1000
        runAsGroup: 1000
        fsGroup: 1000

      containers:
        - name: auth-service
          image: way2news/auth-service:1.0.0
          imagePullPolicy: Always

          ports:
            - name: http
              containerPort: 3000
              protocol: TCP
            - name: metrics
              containerPort: 9090
              protocol: TCP

          env:
            - name: NODE_ENV
              value: "production"
            - name: DATABASE_URL
              valueFrom:
                secretKeyRef:
                  name: auth-service-secrets
                  key: database-url
            - name: REDIS_URL
              valueFrom:
                secretKeyRef:
                  name: auth-service-secrets
                  key: redis-url
            - name: KEYCLOAK_URL
              valueFrom:
                secretKeyRef:
                  name: auth-service-secrets
                  key: keycloak-url

          resources:
            requests:
              memory: "128Mi"
              cpu: "100m"
            limits:
              memory: "256Mi"
              cpu: "500m"

          livenessProbe:
            httpGet:
              path: /health/live
              port: 3000
            initialDelaySeconds: 30
            periodSeconds: 10
            timeoutSeconds: 5
            failureThreshold: 3

          readinessProbe:
            httpGet:
              path: /health/ready
              port: 3000
            initialDelaySeconds: 10
            periodSeconds: 5
            timeoutSeconds: 3
            failureThreshold: 2

          volumeMounts:
            - name: tmp
              mountPath: /tmp

      volumes:
        - name: tmp
          emptyDir: {}

      imagePullSecrets:
        - name: docker-registry-secret
```

### Horizontal Pod Autoscaler
```yaml
apiVersion: autoscaling/v2
kind: HorizontalPodAutoscaler
metadata:
  name: auth-service-hpa
  namespace: way2news
spec:
  scaleTargetRef:
    apiVersion: apps/v1
    kind: Deployment
    name: auth-service

  minReplicas: 3
  maxReplicas: 20

  metrics:
    - type: Resource
      resource:
        name: cpu
        target:
          type: Utilization
          averageUtilization: 70

    - type: Resource
      resource:
        name: memory
        target:
          type: Utilization
          averageUtilization: 80

  behavior:
    scaleDown:
      stabilizationWindowSeconds: 300
      policies:
        - type: Percent
          value: 10
          periodSeconds: 60
    scaleUp:
      stabilizationWindowSeconds: 0
      policies:
        - type: Percent
          value: 100
          periodSeconds: 30
        - type: Pods
          value: 2
          periodSeconds: 30
      selectPolicy: Max
```

---

## 4. CI/CD Pipeline

### GitHub Actions Workflow

```yaml
# .github/workflows/deploy.yml
name: Deploy Pipeline

on:
  push:
    branches: [main]
    tags: ['v*']
  pull_request:
    branches: [main]

env:
  REGISTRY: ghcr.io
  IMAGE_NAME: ${{ github.repository }}

jobs:
  test:
    name: Test
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4

      - uses: actions/setup-node@v4
        with:
          node-version: '22'
          cache: 'npm'

      - name: Install dependencies
        run: npm ci

      - name: Run linter
        run: npm run lint

      - name: Run unit tests
        run: npm run test:unit -- --coverage

      - name: Run type check
        run: npm run type-check

      - name: Upload coverage
        uses: codecov/codecov-action@v4
        with:
          files: ./coverage/lcov.info

  build:
    name: Build & Push
    needs: test
    runs-on: ubuntu-latest
    if: github.event_name == 'push'
    permissions:
      contents: read
      packages: write

    strategy:
      matrix:
        service: [auth-service, user-service, feed-service, content-service]

    steps:
      - uses: actions/checkout@v4

      - name: Log in to Container Registry
        uses: docker/login-action@v3
        with:
          registry: ${{ env.REGISTRY }}
          username: ${{ github.actor }}
          password: ${{ secrets.GITHUB_TOKEN }}

      - name: Build and push Docker image
        uses: docker/build-push-action@v5
        with:
          context: ./services/${{ matrix.service }}
          push: true
          tags: |
            ${{ env.REGISTRY }}/${{ env.IMAGE_NAME }}/${{ matrix.service }}:${{ github.sha }}
            ${{ env.REGISTRY }}/${{ env.IMAGE_NAME }}/${{ matrix.service }}:latest
          cache-from: type=gha
          cache-to: type=gha,mode=max

  deploy-staging:
    name: Deploy to Staging
    needs: build
    runs-on: ubuntu-latest
    if: github.ref == 'refs/heads/main'
    environment: staging

    steps:
      - uses: actions/checkout@v4

      - name: Deploy to staging
        uses: azure/k8s-deploy@v4
        with:
          manifests: |
            k8s/staging/deployment.yaml
            k8s/staging/service.yaml
          images: |
            ${{ env.REGISTRY }}/${{ env.IMAGE_NAME }}/auth-service:${{ github.sha }}
            ${{ env.REGISTRY }}/${{ env.IMAGE_NAME }}/user-service:${{ github.sha }}
          namespace: way2news-staging

      - name: Run smoke tests
        run: npm run test:smoke -- --base-url=https://staging.way2news.com

  deploy-production:
    name: Deploy to Production
    needs: [build, deploy-staging]
    runs-on: ubuntu-latest
    if: startsWith(github.ref, 'refs/tags/v')
    environment: production

    steps:
      - name: Deploy to production (Canary)
        uses: azure/k8s-deploy@v4
        with:
          manifests: |
            k8s/production/canary-deployment.yaml
          images: |
            ${{ env.REGISTRY }}/${{ env.IMAGE_NAME }}/auth-service:${{ github.sha }}
          namespace: way2news
          strategy: canary
          percentage: 5

      - name: Monitor canary (5 min)
        run: sleep 300

      - name: Promote canary to 100%
        if: success()
        uses: azure/k8s-deploy@v4
        with:
          manifests: |
            k8s/production/deployment.yaml
          images: |
            ${{ env.REGISTRY }}/${{ env.IMAGE_NAME }}/auth-service:${{ github.sha }}
          namespace: way2news

      - name: Run smoke tests
        run: npm run test:smoke -- --base-url=https://way2news.com
```

---

## 5. Monitoring & Alerting

### Prometheus Configuration
```yaml
# k8s/monitoring/prometheus.yml
global:
  scrape_interval: 15s
  evaluation_interval: 15s
  external_labels:
    cluster: 'production'
    environment: 'production'

rule_files:
  - 'alerts/*.yml'

alerting:
  alertmanagers:
    - static_configs:
        - targets: ['alertmanager:9093']

scrape_configs:
  - job_name: 'kubernetes-pods'
    kubernetes_sd_configs:
      - role: pod
    relabel_configs:
      - source_labels: [__meta_kubernetes_pod_annotation_prometheus_io_scrape]
        action: keep
        regex: true
      - source_labels: [__meta_kubernetes_pod_annotation_prometheus_io_path]
        action: replace
        regex: (.+)
        target_label: __metrics_path__
```

### Alert Rules
```yaml
# k8s/monitoring/alerts/application.yml
groups:
  - name: application_alerts
    rules:
      - alert: HighErrorRate
        expr: rate(http_requests_total{status=~"5.."}[5m]) / rate(http_requests_total[5m]) > 0.05
        for: 2m
        labels:
          severity: critical
        annotations:
          summary: "High error rate on {{ $labels.service }}"
          description: "Error rate is {{ $value }} for service {{ $labels.service }}"

      - alert: HighLatency
        expr: histogram_quantile(0.95, rate(http_request_duration_seconds_bucket[5m])) > 1
        for: 5m
        labels:
          severity: warning
        annotations:
          summary: "High latency on {{ $labels.service }}"
          description: "P95 latency is {{ $value }}s"

      - alert: PodCrashLooping
        expr: rate(kube_pod_container_status_restarts_total[15m]) > 0
        for: 5m
        labels:
          severity: critical
        annotations:
          summary: "Pod {{ $labels.pod }} is crash looping"
```

### Grafana Dashboard Structure
```
dashboards/
├── overview.json           # System overview
├── infrastructure.json     # K8s, nodes, network
├── application.json        # Service metrics
├── database.json           # PostgreSQL, Redis
├── business.json           # Users, articles, engagement
├── security.json           # Auth, errors, threats
└── cost.json               # Cloud costs
```

---

## 6. Backup & Disaster Recovery

### Backup Strategy

```bash
#!/bin/bash
# backup.sh - Daily backup script

set -e

BACKUP_DIR="/backups"
DATE=$(date +%Y%m%d_%H%M%S)
RETENTION_DAYS=30

# Database backup
pg_dump -h $DB_HOST -U $DB_USER -d $DB_NAME -Fc -Z 9 \
  > "$BACKUP_DIR/postgres_$DATE.dump"

# Upload to S3
aws s3 cp "$BACKUP_DIR/postgres_$DATE.dump" \
  "s3://way2news-backups/postgres_$DATE.dump"

# Redis backup (RDB)
redis-cli -h $REDIS_HOST BGSAVE
aws s3 cp /data/redis/dump.rdb \
  "s3://way2news-backups/redis_$DATE.rdb"

# S3 bucket backup (versioning enabled, this is for extra safety)
aws s3 sync s3://way2news-media s3://way2news-backups/media

# Cleanup old backups
find $BACKUP_DIR -name "*.dump" -mtime +$RETENTION_DAYS -delete
find $BACKUP_DIR -name "*.rdb" -mtime +$RETENTION_DAYS -delete

# Verify backup integrity
pg_restore --list "$BACKUP_DIR/postgres_$DATE.dump" > /dev/null
```

### Disaster Recovery Plan

```
┌─────────────────────────────────────────────────────────┐
│                 DISASTER RECOVERY RUNBOOK                │
├─────────────────────────────────────────────────────────┤
│                                                          │
│  SCENARIO 1: Regional Failure (us-east-1)               │
│  RTO: 4 hours | RPO: 15 minutes                         │
│  ┌─────────────────────────────────────────────────┐   │
│  │ 1. Update Route53 to route to us-west-1          │   │
│  │ 2. Promote us-west read replica to primary       │   │
│  │ 3. Scale up us-west cluster to full capacity     │   │
│  │ 4. Verify data consistency                       │   │
│  │ 5. Monitor for 1 hour before declaring success   │   │
│  └─────────────────────────────────────────────────┘   │
│                                                          │
│  SCENARIO 2: Database Failure                           │
│  RTO: 1 hour | RPO: 15 minutes                          │
│  ┌─────────────────────────────────────────────────┐   │
│  │ 1. Promote read replica to primary               │   │
│  │ 2. Update connection strings                     │   │
│  │ 3. Restore from backup if replica unavailable    │   │
│  │ 4. Investigate root cause                        │   │
│  └─────────────────────────────────────────────────┘   │
│                                                          │
│  SCENARIO 3: Kubernetes Cluster Failure                  │
│  RTO: 30 minutes | RPO: 0                               │
│  ┌─────────────────────────────────────────────────┐   │
│  │ 1. Deploy to secondary region                    │   │
│  │ 2. Update load balancer targets                  │   │
│  │ 3. Verify health of new cluster                  │   │
│  └─────────────────────────────────────────────────┘   │
│                                                          │
└─────────────────────────────────────────────────────────┘
```

---

## 7. Logging Strategy

### Structured Logging

```typescript
// Pino logger configuration
import pino from 'pino';

const logger = pino({
  level: process.env.LOG_LEVEL || 'info',
  formatters: {
    level: (label) => ({ level: label }),
  },
  redact: {
    paths: ['password', 'token', 'secret', '*.Authorization', '*.cookie'],
    censor: '[REDACTED]',
  },
  timestamp: pino.stdTimeFunctions.isoTime,
});

// Usage with request ID propagation
@Injectable()
export class LoggingInterceptor implements NestInterceptor {
  intercept(context: ExecutionContext, next: CallHandler): Observable<any> {
    const req = context.switchToHttp().getRequest();
    const requestId = req.id || uuidv4();

    return next.handle().pipe(
      tap(() => {
        logger.info({
          requestId,
          method: req.method,
          url: req.url,
          statusCode: context.switchToHttp().getResponse().statusCode,
          userId: req.user?.id,
          duration: Date.now() - req.startTime,
        });
      }),
    );
  }
}
```

### Log Aggregation Pipeline

```
┌──────────┐   ┌──────────┐   ┌──────────┐   ┌──────────┐
│ Services │──▶│ Filebeat │──▶│ Logstash │──▶│Elasticse.│
│ (Pino)   │   │ (Shipper)│   │ (Parser) │   │ (Store)  │
└──────────┘   └──────────┘   └──────────┘   └──────────┘
                                                      │
                                                      ▼
                                                   ┌─────┐
                                                   │Kibana│
                                                   │(View)│
                                                   └─────┘
```

---

## 8. Secrets Management

### HashiCorp Vault Integration

```typescript
// Vault configuration
import { Vault } from 'node-vault';

const vault = new Vault({
  endpoint: process.env.VAULT_ADDR,
  token: process.env.VAULT_TOKEN,
});

// Secrets structure
const secretPaths = {
  database: 'secret/way2news/production/database',
  redis: 'secret/way2news/production/redis',
  stripe: 'secret/way2news/production/stripe',
  sendgrid: 'secret/way2news/production/sendgrid',
  keycloak: 'secret/way2news/production/keycloak',
};

// Dynamic database credentials
async function getDatabaseCredentials(): Promise<Credentials> {
  const result = await vault.read('database/creds/way2news-app');
  return {
    username: result.data.username,
    password: result.data.password,
    leaseId: result.lease_id,
    leaseDuration: result.lease_duration,
  };
}

// Automatic credential renewal
setInterval(async () => {
  await vault.sys.renewSelf({ increment: 3600 });
}, 300000); // Renew every 5 minutes
```

### Kubernetes Secrets (for Vault integration)
```yaml
apiVersion: v1
kind: ServiceAccount
metadata:
  name: vault-auth
  namespace: way2news
---
apiVersion: v1
kind: Secret
metadata:
  name: vault-token
  namespace: way2news
  annotations:
    kubernetes.io/service-account.name: vault-auth
type: kubernetes.io/service-account-token
```

---

## 9. Cost Management

### Cost Optimization Strategy

| Optimization | Savings | Implementation |
|--------------|---------|----------------|
| **Spot Instances** | 60-90% on batch jobs | EMR, batch processing |
| **Reserved Instances** | 30-50% on steady state | 1-3 year commitments |
| **Auto-Scaling** | 20-40% on compute | Scale to zero for dev |
| **S3 Intelligent-Tiering** | 30-50% on storage | Automatic tiering |
| **Cache Hit Ratio Target** | 80% reduction in DB load | Redis cache strategy |
| **CDN Optimization** | Reduced origin costs | CloudFront caching |

### Cost Alerting
```yaml
# AWS Budgets alert configuration
alerts:
  - threshold: 80  # Alert at 80% of monthly budget
    email: devops@way2news.com
  - threshold: 95  # Critical alert at 95%
    email: cto@way2news.com, devops@way2news.com
```

### Monthly Cost Projections (Production)

| Service | Monthly Cost (Estimate) |
|---------|------------------------|
| **Kubernetes (EKS)** | $3,000 |
| **PostgreSQL (RDS)** | $1,500 |
| **Redis Cluster** | $800 |
| **OpenSearch** | $1,200 |
| **S3 + CloudFront** | $500 |
| **Load Balancers** | $300 |
| **Monitoring (Grafana)** | $400 |
| **Third-party APIs** | $1,500 |
| **Total** | **$9,200/month** |

---

## 10. Runbooks & Operational Procedures

### Common Operational Tasks

#### Scaling Services
```bash
# Scale auth service to 5 replicas
kubectl scale deployment auth-service -n way2news --replicas=5

# Scale all services by 50%
kubectl get deployments -n way2news -o json | \
  jq '.items[] | .metadata.name' | \
  xargs -I {} kubectl scale deployment {} -n way2news --replicas=5
```

#### Rolling Restart
```bash
# Rolling restart of all services
kubectl rollout restart deployment -n way2news

# Check rollout status
kubectl rollout status deployment/auth-service -n way2news
```

#### Database Query Monitoring
```bash
# Find slow queries
kubectl exec -n way2news postgresql-0 -- psql -c "
  SELECT pid, now() - pg_stat_activity.query_start AS duration, query
  FROM pg_stat_activity
  WHERE (now() - pg_stat_activity.query_start) > interval '5 minutes'
  ORDER BY now() - pg_stat_activity.query_start DESC;
"
```

#### Cache Management
```bash
# Flush all Redis cache
kubectl exec -n way2news redis-master-0 -- redis-cli FLUSHALL

# Clear specific cache keys
kubectl exec -n way2news redis-master-0 -- redis-cli KEYS "article:*" | xargs redis-cli DEL
```

#### Log Analysis
```bash
# Find errors in auth service logs
kubectl logs -n way2news -l app=auth-service --tail=1000 | grep ERROR

# Count error rate
kubectl logs -n way2news -l app=auth-service --since=1h | grep ERROR | wc -l
```

---

## Conclusion

This DevOps guide provides a comprehensive operational foundation for Way2News. The infrastructure is designed for reliability, scalability, and operational excellence from day one.

The combination of Infrastructure as Code, automated CI/CD, comprehensive monitoring, and well-documented runbooks ensures the platform can operate reliably at scale while maintaining security and cost efficiency.

---

*Document Approved by DevOps Leadership*

_________________________
Staff DevOps Engineer, Way2News

_________________________
CTO, Way2News

_________________________
VP Engineering, Way2News