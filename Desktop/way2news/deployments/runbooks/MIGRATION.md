# Database Migration Runbook

## Overview

This project uses a migration-first approach. All database changes must go through proper migrations, never auto-migration in production.

## Migration Tooling

We use a shared migration library located at `packages/db-migrations`:

```typescript
// Usage in services
import { runMigrations, rollbackMigration } from '@way2news/db-migrations';

// Apply pending migrations
await runMigrations({
  direction: 'up',
  dryRun: false,
});

// Rollback last migration
await rollbackMigration({
  dryRun: false,
});
```

## Creating a New Migration

### 1. Generate Migration File

```bash
# From repository root
npm run migrate:create -- --name=add_user_preferences_table

# Or using the migration CLI directly
npx ts-node packages/db-migrations/bin/migrate.ts create add_user_preferences_table
```

This creates a file like:
```
packages/db-migrations/migrations/20240101_120000_add_user_preferences_table.ts
```

### 2. Write the Migration

```typescript
// packages/db-migrations/migrations/20240101_120000_add_user_preferences_table.ts
import { Migration } from '../src/types';
import { DataType, newDb } from 'pg-mem';

export const up: Migration = {
  async up(db): Promise<void> {
    await db.query(`
      CREATE TABLE user_preferences (
        id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
        user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
        theme VARCHAR(20) DEFAULT 'light',
        notifications_enabled BOOLEAN DEFAULT true,
        email_frequency VARCHAR(20) DEFAULT 'daily',
        created_at TIMESTAMPTZ DEFAULT NOW(),
        updated_at TIMESTAMPTZ DEFAULT NOW()
      );

      CREATE INDEX idx_user_preferences_user_id ON user_preferences(user_id);
    `);
  },

  async down(db): Promise<void> {
    await db.query('DROP TABLE IF EXISTS user_preferences;');
  },
};
```

### 3. Best Practices for Migrations

**Always:**
- Make migrations idempotent when possible
- Include both `up` and `down` functions
- Add indexes for foreign keys and frequently queried columns
- Use descriptive migration names
- Test the `down` function

**Never:**
- Modify existing migration files after they are committed
- Use `ALTER TABLE` to rename columns (create new, migrate data, drop old)
- Drop columns directly (add deprecated_at, clean up later)
- Add NOT NULL constraints without a default on large tables

## Applying Migrations Locally

### 1. Ensure Database is Running

```bash
# Start local database
docker compose up -d postgres

# Verify connection
npm run db:status
```

### 2. Run Migrations in Dry Run First

```bash
# Preview what will run
npm run migrate:up -- --dry-run

# Expected output:
# Migration: 20240101_120000_add_user_preferences_table.ts
# SQL:
#   CREATE TABLE user_preferences (...)
#   CREATE INDEX idx_user_preferences_user_id ...
# [DRY RUN] Would apply 1 migration(s)
```

### 3. Apply Migrations

```bash
# Apply all pending migrations
npm run migrate:up

# Apply with verbose output
npm run migrate:up -- --verbose

# Verify tables created
npm run db:query -- --sql="SELECT tablename FROM pg_tables WHERE schemaname = 'public';"
```

### 4. Verify Migration Status

```bash
# Check migration status
npm run migrate:status

# Expected output:
# Migration ID | Name                                      | Applied At
# -------------+------------------------------------------+-----------
# 20231201_01  | create_users_table                        | 2024-01-01
# 20231215_02  | add_user_email_index                       | 2024-01-15
# 20240101_03  | add_user_preferences_table                 | PENDING
```

## Applying Migrations to Staging

### 1. Deploy Migration Job

```bash
# Deploy migration job to staging
kubectl apply -f deployments/kubernetes/jobs/migration-staging.yaml

# Monitor migration job
kubectl get jobs -n way2news-staging
kubectl logs job/migrate-staging -n way2news-staging -f
```

### 2. Verify Staging Migration

```bash
# Connect to staging database
kubectl exec -it deploy/postgres-staging -n way2news-staging -- psql -U way2news

# Check migrations table
\dt
SELECT * FROM schema_migrations ORDER BY applied_at DESC LIMIT 5;
```

### 3. Run Smoke Tests

```bash
# Test the new functionality
npm run test:smoke -- --env=staging --feature=user-preferences
```

## Applying Migrations to Production

### 1. Pre-migration Checklist

- [ ] Migration tested locally
- [ ] Migration applied to staging successfully
- [ ] Staging smoke tests passing
- [ ] Migration reviewed by second engineer
- [ ] Backup confirmed (last 24 hours)
- [ ] Maintenance window scheduled (if needed)
- [ ] On-call engineer available
- [ ] Rollback plan prepared

### 2. Create Production Migration Job

```yaml
# deployments/kubernetes/jobs/migrate-prod-YYYYMMDD.yaml
apiVersion: batch/v1
kind: Job
metadata:
  name: migrate-prod-YYYYMMDD
  namespace: way2news
spec:
  ttlSecondsAfterFinished: 3600
  template:
    spec:
      serviceAccountName: way2news-sa
      containers:
        - name: migrate
          image: way2news/db-migrations:1.0.0
          env:
            - name: NODE_ENV
              value: "production"
            - name: SKIP_MIGRATIONS
              value: "false"
          envFrom:
            - secretRef:
                name: way2news-secrets
            - configMapRef:
                name: way2news-config
      restartPolicy: OnFailure
```

### 3. Deploy and Monitor

```bash
# Apply migration job
kubectl apply -f deployments/kubernetes/jobs/migrate-prod-YYYYMMDD.yaml

# Monitor job status
kubectl get job migrate-prod-YYYYMMDD -n way2news -w

# View logs
kubectl logs job/migrate-prod-YYYYMMDD -n way2news -f

# Verify completion
kubectl get job migrate-prod-YYYYMMDD -n way2news
# Should show: 1/1 COMPLETE
```

### 4. Verify Production Migration

```bash
# Connect to production database
kubectl exec -it deploy/postgres -n way2news -- psql -U way2news_app -d way2news

# Check migrations table
SELECT * FROM schema_migrations ORDER BY applied_at DESC LIMIT 5;

# Verify new table/index exists
\d user_preferences
```

## Handling Migration Failures

### 1. Identify Failure

```bash
# Check job status
kubectl get job migrate-prod-YYYYMMDD -n way2news

# Get job logs
kubectl logs job/migrate-prod-YYYYMMDD -n way2news --previous
```

### 2. Common Failures and Solutions

**Connection Timeout:**
```
Error: Connection timeout to database
Solution: Check security groups, network policies, database health
```

**Constraint Violation:**
```
Error: INSERT has more columns than specified
Solution: Check data compatibility, may need data cleanup first
```

**Lock Timeout:**
```
Error: could not obtain lock on row
Solution: Retry migration during low-traffic period
```

**Disk Space:**
```
Error: no space left on device
Solution: Scale up storage, cleanup old data
```

### 3. Retry Strategy

```bash
# Delete failed job
kubectl delete job migrate-prod-YYYYMMDD -n way2news

# Fix the issue

# Re-run migration
kubectl apply -f deployments/kubernetes/jobs/migrate-prod-YYYYMMDD.yaml
```

### 4. Emergency Stop

If migration is causing critical issues:

```bash
# Delete the migration job (stops execution)
kubectl delete job migrate-prod-YYYYMMDD -n way2news

# Initiate emergency rollback
# (See Rollback Procedures below)
```

## Rollback Procedures

### When to Rollback

Rollback a migration if:
- It causes data corruption
- It breaks existing functionality
- It cannot be fixed quickly
- It causes unacceptable downtime

### Rollback Steps

**1. Stop the application to prevent new writes:**

```bash
# Scale down services
kubectl scale deployment/user-service --replicas=0 -n way2news
kubectl scale deployment/content-service --replicas=0 -n way2news
# ... scale down all services
```

**2. Run rollback migration:**

```bash
# Create rollback job
kubectl apply -f deployments/kubernetes/jobs/rollback-prod-YYYYMMDD.yaml

# Monitor rollback
kubectl logs job/rollback-prod-YYYYMMDD -n way2news -f
```

**3. Verify rollback:**

```bash
# Check migration status
kubectl exec -it deploy/postgres -n way2news -- psql -U way2news_app -d way2news \
  -c "SELECT * FROM schema_migrations ORDER BY applied_at DESC LIMIT 5;"

# Verify data restored
kubectl exec -it deploy/postgres -n way2news -- psql -U way2news_app -d way2news \
  -c "SELECT COUNT(*) FROM users; -- check expected count"
```

**4. Scale services back up:**

```bash
# Scale services back to normal
kubectl scale deployment/user-service --replicas=3 -n way2news
kubectl scale deployment/content-service --replicas=3 -n way2news
# ... scale up all services
```

## Zero-Downtime Migration Patterns

### Pattern 1: Expand-Contract (Backward-Compatible Changes)

Use for: Adding new tables, columns, indexes

**Phase 1 - Expand (Safe):**
```sql
-- Add new column (nullable or with default)
ALTER TABLE users ADD COLUMN preferences JSONB;

-- Add new table
CREATE TABLE user_preferences (...);
```

**Phase 2 - Deploy Application:**
Deploy code that uses the new schema

**Phase 3 - Contract (Cleanup):**
After code is fully deployed and old code is retired:
```sql
-- Make column NOT NULL if needed (only after all old code is gone)
ALTER TABLE users ALTER COLUMN preferences SET NOT NULL;
```

### Pattern 2: Shadow Table

Use for: Dangerous data transformations

**Steps:**
1. Create shadow table with new structure
2. Create trigger to keep both tables in sync
3. Backfill data from old table to shadow table
4. Verify data integrity
5. Swap table names (atomic operation)
6. Drop old table

```sql
-- Step 1: Create shadow table
CREATE TABLE users_new (LIKE users INCLUDING ALL);

-- Step 2: Add trigger
CREATE OR REPLACE FUNCTION sync_users() RETURNS TRIGGER AS $$
BEGIN
  IF TG_OP = 'INSERT' THEN
    INSERT INTO users_new VALUES (NEW.*);
    RETURN NEW;
  ELSIF TG_OP = 'UPDATE' THEN
    UPDATE users_new SET * = NEW.* WHERE id = OLD.id;
    RETURN NEW;
  ELSIF TG_OP = 'DELETE' THEN
    DELETE FROM users_new WHERE id = OLD.id;
    RETURN OLD;
  END IF;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER sync_users
BEFORE INSERT OR UPDATE OR DELETE ON users
FOR EACH ROW EXECUTE FUNCTION sync_users();

-- Step 3: Backfill (run in batches)
INSERT INTO users_new SELECT * FROM users WHERE id > $last_id ORDER BY id LIMIT 1000;

-- Step 5: Swap tables
BEGIN;
ALTER TABLE users RENAME TO users_old;
ALTER TABLE users_new RENAME TO users;
COMMIT;

-- Step 6: Cleanup (after verification)
DROP TABLE users_old;
DROP FUNCTION sync_users();
```

### Pattern 3: Online Index Creation

Use for: Adding indexes to large tables

```sql
-- PostgreSQL supports concurrent index creation
CREATE INDEX CONCURRENTLY idx_users_email ON users(email);

-- Avoid standard CREATE INDEX on large tables as it locks the table
```

### Pattern 4: Blue-Green Database

Use for: Major schema changes

1. Maintain two database schemas (blue = current, green = new)
2. Run migrations on green schema
3. Deploy new application version that can read both schemas
4. Dual-write to both schemas during transition
5. Cut over traffic to green
6. Decommission blue schema

## Migration Best Practices Summary

1. **Always test migrations locally first**
2. **Make migrations idempotent when possible**
3. **Include both up and down migrations**
4. **Use zero-downtime patterns for production**
5. **Monitor migration progress on large tables**
6. **Have a rollback plan ready**
7. **Never modify committed migrations**
8. **Keep migrations small and focused**
9. **Document non-obvious migration steps**
10. **Schedule production migrations during low-traffic periods**
