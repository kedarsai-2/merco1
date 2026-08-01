# Incident Response Runbook

## Initial Response (First 5 Minutes)

### 1. Acknowledge and Assess

When an alert fires or incident is reported:

```
1. Acknowledge the alert in PagerDuty
2. Join #incidents Slack channel
3. Assess initial scope:
   - What is failing?
   - Who is affected?
   - When did it start?
4. Post initial message:
   "Incident declared: [brief description]. Investigating. [your name]"
```

### 2. Gather Initial Information

```bash
# Check pod status
kubectl get pods -n way2news

# Check recent events
kubectl get events -n way2news --sort-by='.lastTimestamp' | tail -20

# Check pod logs
kubectl logs -l app=user-service -n way2news --tail=100 --since=15m

# Check resource usage
kubectl top pods -n way2news
```

### 3. Determine Severity

| Severity | Description | Response Time | Example |
|----------|-------------|---------------|---------|
| SEV1 | Complete outage, all users affected | 5 minutes | Service down, database unreachable |
| SEV2 | Major feature broken, many users affected | 15 minutes | Login failing, no content loading |
| SEV3 | Minor feature degraded, some users affected | 1 hour | Slow search, occasional errors |
| SEV4 | Minimal impact, workaround available | Next business day | Cosmetic issues, non-critical errors |

## Severity Classification

### SEV1 - Critical

**Criteria:**
- Complete service unavailability
- Data integrity risk
- Security breach

**Actions:**
1. Page on-call manager immediately
2. Start incident call
3. Begin mitigation (rollback, scale, restart)
4. Notify CTO and VP Engineering

### SEV2 - High

**Criteria:**
- Core feature completely broken
- >25% of users affected
- Revenue impact

**Actions:**
1. Page on-call engineer
2. Investigate root cause
3. Deploy fix or rollback within 30 minutes
4. Notify engineering manager

### SEV3 - Medium

**Criteria:**
- Non-core feature degraded
- <25% of users affected
- No revenue impact

**Actions:**
1. Notify team in Slack
2. Investigate during business hours
3. Schedule fix if needed
4. Update status page

### SEV4 - Low

**Criteria:**
- Cosmetic issues
- Edge cases failing
- Non-production environments

**Actions:**
1. Create ticket in Linear
2. Fix in next sprint
3. No immediate notification required

## Common Incidents and Resolution Steps

### 1. High Memory Usage

**Symptoms:**
- OOMKilled pods
- Increased latency
- Swap usage high

**Resolution:**
```bash
# Identify affected pods
kubectl top pods -n way2news --sort-by=memory

# Check pod logs for OOM
kubectl logs <pod-name> -n way2news | grep -i "oom\|killed"

# Restart affected pods
kubectl rollout restart deployment/<service-name> -n way2news

# Scale up temporarily if needed
kubectl scale deployment/<service-name> --replicas=5 -n way2news
```

### 2. Database Connection Exhaustion

**Symptoms:**
- "Too many connections" errors
- Service latency spike
- Database pods not scheduling

**Resolution:**
```bash
# Check connection count
kubectl exec -it postgres-0 -n way2news -- psql -U postgres -c "SELECT count(*) FROM pg_stat_activity;"

# Check pool settings
kubectl describe configmap way2news-config -n way2news | grep POOL

# Reduce pool size if needed
kubectl patch configmap way2news-config -n way2news -p '{"data":{"POSTGRES_POOL_MAX":"10"}}'

# Restart affected services
kubectl rollout restart deployment/user-service -n way2news
```

### 3. Kafka Consumer Lag

**Symptoms:**
- Messages accumulating
- Processing delays
- Consumer group showing lag

**Resolution:**
```bash
# Check consumer lag
kubectl exec -it kafka-0 -n way2news -- kafka-consumer-groups.sh --bootstrap-server localhost:9092 --group way2news-prod --describe

# Restart lagging consumers
kubectl rollout restart deployment/notification-service -n way2news

# Scale consumers if needed
kubectl scale deployment/notification-service --replicas=3 -n way2news
```

### 4. Redis Memory Pressure

**Symptoms:**
- Eviction warnings
- Cache miss rate increasing
- Slow responses

**Resolution:**
```bash
# Check Redis memory
kubectl exec -it redis-0 -n way2news -- redis-cli info memory

# Check eviction count
kubectl exec -it redis-0 -n way2news -- redis-cli info stats | grep evicted

# Flush non-essential keys if needed (careful!)
kubectl exec -it redis-0 -n way2news -- redis-cli FLUSHDB async

# Restart Redis pod
kubectl rollout restart statefulset/redis -n way2news
```

### 5. Pod Crash Loops

**Symptoms:**
- Pods in CrashLoopBackOff state
- Continuous restarts
- Logs show repeated startup failures

**Resolution:**
```bash
# Get pod events
kubectl describe pod <pod-name> -n way2news

# Get recent logs
kubectl logs <pod-name> -n way2news --previous --tail=100

# Check for common issues:
# - Missing secrets
kubectl get secrets way2news-secrets -n way2news
# - ConfigMap issues
kubectl get configmap way2news-config -n way2news
# - Volume mount issues
kubectl describe pod <pod-name> -n way2news | grep -A5 "Mounts:"

# Fix issue and restart
kubectl delete pod <pod-name> -n way2news
```

## Escalation Paths

### When to Escalate

Escalate immediately if:
- Not resolved within 30 minutes (SEV1/2)
- Root cause unknown after 15 minutes
- Multiple services affected
- Customer data at risk

### Escalation Chain

```
Level 1: On-call Engineer
  |
  v
Level 2: Engineering Team Lead
  |
  v
Level 3: Engineering Manager
  |
  v
Level 4: VP Engineering / CTO
```

### Escalation Commands

```bash
# Page on-call (via PagerDuty)
pd incident escalate <incident-id>

# Page manager
pd incident escalate --level=manager <incident-id>

# Emergency page for SEV1
pd incident trigger --severity=1 --title="SEV1: [description]"
```

## Communication Templates

### Initial Incident Declaration

```
**Incident Declared: [Title]**
Severity: SEV[1-4]
Started: [HH:MM UTC]
Status: Investigating

Impact:
- [Who/what is affected]

Initial Assessment:
- [What we know so far]

Next Steps:
- [Immediate actions being taken]

Incident commander: [your name]
```

### Status Update (Every 15-30 minutes)

```
**Status Update: [Time] UTC**
Status: Investigating | Identified | Mitigating | Resolved

Progress:
- [What we've found/done]

Current Actions:
- [What's happening now]

Estimated Resolution: [time or "unknown"]

Next Update: [time]
```

### Incident Resolved

```
**Incident Resolved: [Title]**
Duration: [X hours Y minutes]
Severity: SEV[X]

Summary:
[Brief description of what happened and impact]

Root Cause:
[What caused the incident]

Resolution:
[How it was fixed]

Action Items:
- [ ] [Follow-up task]
- [ ] Post-mortem scheduled for [date]

Timeline: [link to timeline]
```

### Customer-Facing Status Page Update

```
**Service Issue: [Brief Title]**
[Time] UTC - We are investigating reports of [issue description]. Our team is actively working to resolve this. We will provide an update within 30 minutes.

[Time] UTC - We have identified the cause of the issue and are implementing a fix. We expect service to be restored by [time] UTC.

[Time] UTC - This issue has been resolved. Service has been restored. We apologize for the inconvenience and will share a detailed post-mortem within 48 hours.
```
