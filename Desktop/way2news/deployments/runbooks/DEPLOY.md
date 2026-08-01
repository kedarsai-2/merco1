# Deployment Runbook

## Pre-deployment Checklist

Before initiating any deployment, verify the following:

- [ ] All CI/CD pipeline stages are green
- [ ] Unit tests passing: `npm test`
- [ ] Integration tests passing: `npm run test:integration`
- [ ] Security scan completed: `npm run security:scan`
- [ ] Database migrations reviewed and tested
- [ ] Configuration changes documented
- [ ] Rollback plan prepared and tested
- [ ] On-call engineer notified
- [ ] Stakeholders notified of deployment window
- [ ] Monitoring dashboards accessible
- [ ] Recent database backup confirmed
- [ ] No ongoing incidents (check PagerDuty)
- [ ] TLS/WAF controls verified (`deployments/runbooks/SECURITY-NETWORK.md`)
- [ ] Backup/restore readiness validated (`deployments/runbooks/BACKUP-DR.md`)

## Deployment Steps

### 1. Prepare the Release

```bash
# Create release branch
git checkout main
git pull origin main
git checkout -b release/v1.x.x

# Tag the release
git tag -a v1.x.x -m "Release v1.x.x: Description of changes"
git push origin v1.x.x
```

### 2. Build and Push Docker Images

```bash
# Build all service images
docker build -t way2news/user-service:v1.x.x ./services/user-service
docker build -t way2news/content-service:v1.x.x ./services/content-service
docker build -t way2news/feed-service:v1.x.x ./services/feed-service
docker build -t way2news/notification-service:v1.x.x ./services/notification-service
docker build -t way2news/analytics-service:v1.x.x ./services/analytics-service
docker build -t way2news/monetization-service:v1.x.x ./services/monetization-service

# Push to registry
docker push way2news/user-service:v1.x.x
docker push way2news/content-service:v1.x.x
docker push way2news/feed-service:v1.x.x
docker push way2news/notification-service:v1.x.x
docker push way2news/analytics-service:v1.x.x
docker push way2news/monetization-service:v1.x.x
```

### 3. Apply Kubernetes Manifests

```bash
# Update image tags in deployment
sed -i 's/image: way2news\/user-service:.*/image: way2news\/user-service:v1.x.x/g' deployments/kubernetes/base/deployment.yaml

# Apply to cluster
kubectl apply -f deployments/kubernetes/base/namespace.yaml
kubectl apply -f deployments/kubernetes/base/configmap.yaml
kubectl apply -f deployments/kubernetes/base/deployment.yaml
kubectl apply -f deployments/kubernetes/base/service.yaml

# Monitor rollout
kubectl rollout status deployment/user-service -n way2news
kubectl rollout status deployment/content-service -n way2news
kubectl rollout status deployment/feed-service -n way2news
kubectl rollout status deployment/notification-service -n way2news
kubectl rollout status deployment/analytics-service -n way2news
kubectl rollout status deployment/monetization-service -n way2news
```

## Canary Deployment

For high-risk changes, use canary deployment:

### 1. Deploy Canary (10% traffic)

```bash
# Create canary deployment with reduced replicas
kubectl scale deployment user-service --replicas=1 -n way2news

# Update canary with new version
kubectl set image deployment/user-service user-service=way2news/user-service:v1.x.x -n way2news

# Monitor canary metrics for 15-30 minutes
watch kubectl get pods -n way2news -l app=user-service
```

### 2. Canary Validation

Monitor these metrics during canary period:
- Error rate (target: < 0.1%)
- Latency p99 (target: < 500ms)
- Memory usage stable
- No increase in 5xx responses

### 3. Promote or Rollback Canary

**Promote:**
```bash
kubectl scale deployment user-service --replicas=3 -n way2news
```

**Rollback:**
```bash
kubectl rollout undo deployment/user-service -n way2news
```

## Rollback Procedure

### Automated Rollback (Recommended)

```bash
# Rollback to previous version
kubectl rollout undo deployment/user-service -n way2news

# Verify rollback
kubectl rollout status deployment/user-service -n way2news
```

### Manual Rollback to Specific Version

```bash
# List rollout history
kubectl rollout history deployment/user-service -n way2news

# Rollback to specific revision
kubectl rollout undo deployment/user-service --to-revision=5 -n way2news
```

### Full Service Rollback

```bash
# Rollback all services
for service in user content feed notification analytics monetization; do
  kubectl rollout undo deployment/${service}-service -n way2news
done

# Verify all rolled back
kubectl rollout status deployment/user-service -n way2news
kubectl rollout status deployment/content-service -n way2news
# ... etc
```

## Post-deployment Verification

### 1. Health Checks

```bash
# Verify all pods running
kubectl get pods -n way2news

# Check pod logs
kubectl logs -l app=user-service -n way2news --tail=50

# Verify service endpoints
curl -f https://api.way2news.example/v1/health/ready
```

### 2. Smoke Tests

```bash
# Run smoke tests
npm run test:smoke -- --env=production

# Test critical user flows
# - User registration/login
# - Content creation and retrieval
# - Feed generation
# - Notification delivery
```

### 3. Monitor for 30 Minutes

- Watch Grafana dashboards
- Monitor error rates in Datadog/New Relic
- Check Kubernetes events for warnings
- Monitor database connections
- Confirm WAF challenge/block metrics are stable
- Confirm backup scheduler and WAL archival health

## Emergency Rollback

In case of critical failure:

### 1. Immediate Actions

```bash
# Emergency rollback all services
kubectl rollout undo deployment/user-service -n way2news
kubectl rollout undo deployment/content-service -n way2news
kubectl rollout undo deployment/feed-service -n way2news
kubectl rollout undo deployment/notification-service -n way2news
kubectl rollout undo deployment/analytics-service -n way2news
kubectl rollout undo deployment/monetization-service -n way2news

# Verify pods are healthy
kubectl get pods -n way2news
```

### 2. Declare Incident

- Page on-call lead via PagerDuty
- Create incident channel #incident-YYYY-MM-DD
- Notify engineering manager

### 3. Post-Incident

- Document incident timeline
- Conduct blameless post-mortem
- Create follow-up tickets for root cause
