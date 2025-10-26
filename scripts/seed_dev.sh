#!/usr/bin/env bash
set -euo pipefail

DB_URI="postgresql://${DB_USER:-postgres}:${POSTGRES_PASSWORD:-password}@${DB_HOST:-localhost}:${DB_PORT:-5432}/${DB_NAME:-supabase}"

if [ ! -f supabase/seeds/demo_data.sql ]; then
  echo "Missing supabase/seeds/demo_data.sql"
  exit 1
fi

echo ">> Seeding demo data"
psql "$DB_URI" -f supabase/seeds/demo_data.sql

echo ">> Seed completed"

