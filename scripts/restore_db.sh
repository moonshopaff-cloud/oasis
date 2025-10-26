#!/usr/bin/env bash
set -euo pipefail

if [ $# -ne 1 ]; then
  echo "Usage: $0 path/to/backup.sql.enc"
  exit 1
fi

BACKUP_FILE="$1"
PASSPHRASE="${BACKUP_PASSPHRASE:-oasis-demo-passphrase}"

if [ ! -f "${BACKUP_FILE}" ]; then
  echo "Backup file not found: ${BACKUP_FILE}"
  exit 1
fi

WORKFILE="${BACKUP_FILE%.enc}"

if [[ "${BACKUP_FILE}" == *.enc ]]; then
  echo ">> Decrypting backup"
  openssl enc -d -aes-256-cbc -pbkdf2 -pass pass:"${PASSPHRASE}" -in "${BACKUP_FILE}" -out "${WORKFILE}"
else
  WORKFILE="${BACKUP_FILE}"
fi

echo ">> Restoring Supabase database from ${WORKFILE}"
PGPASSWORD=${POSTGRES_PASSWORD:-password} pg_restore \
  --host="${DB_HOST:-localhost}" \
  --dbname="${DB_NAME:-supabase}" \
  --username="${DB_USER:-postgres}" \
  --clean \
  --if-exists \
  "${WORKFILE}"

if [[ -f "${WORKFILE}" && "${WORKFILE}" != "${BACKUP_FILE}" ]]; then
  rm "${WORKFILE}"
fi

echo ">> Restore complete"
