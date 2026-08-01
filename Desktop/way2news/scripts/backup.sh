#!/usr/bin/env bash
# ─────────────────────────────────────────────────────────────────────
# way2news-backup.sh — Postgres + media assets backup
#
# Requires:
#   PGHOST, PGPORT, PGUSER, PGPASSWORD (or .pgpass)
#   MEDIA_DIR (absolute path to local storage)
#   BACKUP_DIR (where .sql.gz files land)
#
# Usage: bash scripts/backup.sh [daily|weekly]
# ─────────────────────────────────────────────────────────────────────
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
MEDIA_DIR="${MEDIA_DIR:-${ROOT}/services/content-service/media/uploads}"
BACKUP_DIR="${BACKUP_DIR:-${ROOT}/backups}"
TIMESTAMP="$(date -u +%Y%m%dT%H%M%SZ)"
SCOPE="${1:-daily}"
RETENTION_DAYS="${RETENTION_DAYS:-7}"

if ! command -v pg_dump &>/dev/null; then
  echo "ERROR: pg_dump not found — install PostgreSQL client tools." >&2
  exit 1
fi

mkdir -p "${BACKUP_DIR}"

DBNAME="${PGDATABASE:-way2news_content}"
ARCHIVE="${BACKUP_DIR}/backup_${SCOPE}_${TIMESTAMP}.tar"

echo "[backup] scope=${SCOPE} db=${DBNAME} media=${MEDIA_DIR} → ${ARCHIVE}"

export PGPASSWORD="${PGPASSWORD:-}"

pg_dump \
  --host="${PGHOST:-localhost}" \
  --port="${PGPORT:-5432}" \
  --username="${PGUSER:-postgres}" \
  --dbname="${DBNAME}" \
  --format=tar \
  --verbose \
  --no-owner \
  --no-acl \
  --file="${ARCHIVE}" \
  --exclude-table-data='analytics_events' 2>&1 | tail -5

if [ ! -s "${ARCHIVE}" ]; then
  echo "ERROR: pg_dump produced an empty archive." >&2
  rm -f "${ARCHIVE}"
  exit 1
fi

SIZE_BYTES=$(stat -f%z "${ARCHIVE}" 2>/dev/null || stat --printf="%s" "${ARCHIVE}" 2>/dev/null || echo 0)
echo "[backup] dump complete — ${SIZE_BYTES} bytes"

echo "[media] archiving uploads from ${MEDIA_DIR}"
tar -czf "${ARCHIVE%.tar}-media.tar.gz" \
  --exclude='*.tmp' \
  -C "${MEDIA_DIR}" . 2>/dev/null || echo "[media] warning: upload dir empty or missing"

echo "[backup] pruning archives older than ${RETENTION_DAYS} days"
find "${BACKUP_DIR}" -name "backup_*" -type f -mtime "+${RETENTION_DAYS}" -delete -print 2>/dev/null || true

echo "[backup] done — $(ls -1 "${BACKUP_DIR}"/backup_${SCOPE}_*.tar 2>/dev/null | wc -l) ${SCOPE} archives kept"
