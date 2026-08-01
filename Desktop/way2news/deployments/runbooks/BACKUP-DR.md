# Backup and Disaster Recovery Runbook

## Goal

Define backup, restore, and disaster recovery procedures with measurable RPO/RTO targets.

## SLO Targets

- **RPO**: 15 minutes
- **RTO**: 60 minutes

## Backup Baseline

1. Enable automated PostgreSQL base backups daily.
2. Enable WAL archiving for point-in-time recovery (PITR).
3. Replicate backups to a second region/account.
4. Encrypt backups at rest and in transit.
5. Retain:
   - Daily backups for 30 days
   - Weekly backups for 12 weeks
   - Monthly backups for 12 months

## Required Operational Checks

- [ ] Latest backup timestamp < 24h old
- [ ] WAL archival pipeline healthy
- [ ] Restore test completed in last 30 days
- [ ] Backup encryption keys validated
- [ ] Access to backup storage restricted and audited

## Restore Procedure (PITR)

1. Freeze writes by scaling API deployments to zero or enabling maintenance mode.
2. Provision restore target database from latest base backup.
3. Replay WAL logs to required recovery timestamp.
4. Validate data integrity and critical tables.
5. Switch application connection endpoint to restored database.
6. Bring services back online gradually and run smoke tests.

## Drill Procedure (Monthly)

1. Select target recovery point in staging.
2. Execute full restore from backup + WAL replay.
3. Measure actual RTO and RPO.
4. Validate critical user flows and analytics ingestion.
5. Record evidence and action items.

## Failure Escalation

Escalate immediately if:

- Backup job fails for 2 consecutive runs
- WAL archive lag exceeds RPO target
- Restore drill misses RTO target by >20%

Escalation path:

1. On-call engineer
2. Infra lead
3. Engineering manager/CTO (SEV1 if backup unavailable)
