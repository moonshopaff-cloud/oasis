#!/usr/bin/env bash
set -euo pipefail

BACKUP_DIR="${1:-backups}"
PASSPHRASE="${BACKUP_PASSPHRASE:-oasis-demo-passphrase}"
TIMESTAMP="$(date -u +"%Y%m%dT%H%M%SZ")"
FILENAME="oasis_backup_${TIMESTAMP}.sql"
ARCHIVE="${FILENAME}.enc"

mkdir -p "${BACKUP_DIR}"

echo ">> Dumping Supabase database to ${BACKUP_DIR}/${FILENAME}"
PGPASSWORD=${POSTGRES_PASSWORD:-password} pg_dump \
  --host="${DB_HOST:-localhost}" \
  --dbname="${DB_NAME:-supabase}" \
  --username="${DB_USER:-postgres}" \
  --format=custom \
  --file="${BACKUP_DIR}/${FILENAME}"

echo ">> Encrypting backup with AES-256"
openssl enc -aes-256-cbc -pbkdf2 -pass pass:"${PASSPHRASE}" -in "${BACKUP_DIR}/${FILENAME}" -out "${BACKUP_DIR}/${ARCHIVE}"
rm "${BACKUP_DIR}/${FILENAME}"

echo ">> Backup complete: ${BACKUP_DIR}/${ARCHIVE}"
