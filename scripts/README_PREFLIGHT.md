Preflight & Seed helper

This script helps you validate your local or staging environment before deployment.

Files:
- preflight_and_seed.ps1: PowerShell script that:
  - Loads .env file into environment variables
  - Checks required env vars (SUPABASE_URL, SUPABASE_SERVICE_ROLE_KEY)
  - Runs `supabase migration up`
  - Optionally runs a set of smoke SQL queries if PG_CONN is set

Usage (PowerShell):

1. Ensure demo users exist in Supabase Auth (demo1@oasis.app and demo2@oasis.app)
2. Create an env file (e.g. `.env.staging`) with at least:
   SUPABASE_URL=...
   SUPABASE_SERVICE_ROLE_KEY=...
   PG_CONN=postgres://user:pass@host:5432/dbname

3. Run the script:

```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\preflight_and_seed.ps1 -EnvFile ".env.staging"
```

Notes:
- The script relies on the `supabase` CLI and `psql` being available in PATH.
- The script will abort if required env variables are missing.
- The migration file `20251019120000_seed_demo_users.sql` must be in `supabase/migrations` (already added).

Additional notes:
- If you run in production (set OASIS_ENV=production in your env file), `preflight_and_seed.ps1` will require `OASIS_AI_LICENSE_SECRET` to be set and will abort otherwise.
- The frontend simulation mode can be enabled for local dev by passing `--dart-define=FLUTTER_SIMULATE_SUPABASE=true` to Flutter. By default the app attempts to connect to Supabase when `SUPABASE_URL` and `SUPABASE_ANON_KEY` are provided.
- To deploy Edge Functions and run smoke tests (including optional AI health check), use:

```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\deploy_and_smoke.ps1 -EnvFile ".env.staging" -AIServiceUrl "http://localhost:8000"
```
