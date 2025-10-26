#!/usr/bin/env bash
set -euo pipefail
PATCH="${1:-}"
if [ -z "$PATCH" ]; then echo "Usage: $0 path_to_patch.zip"; exit 1; fi
TMP="$(mktemp -d)"
unzip -oq "$PATCH" -d "$TMP"
rsync -a "$TMP/ai_service/" ai_service/ || true
rsync -a "$TMP/frontend_flutter/" frontend_flutter/ || true
rsync -a "$TMP/billing/" billing/ || true
rsync -a "$TMP/supabase/" supabase/ || true
echo "Patch appliqué. Redémarrage..."
docker compose restart oasis-ai || true
