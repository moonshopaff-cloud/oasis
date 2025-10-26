# Scripts

## sync_pricing_registry.ts

Synchronise `billing/pricing.json` vers la table `public.modules` (champs `price_cents` et `metadata.category`/`metadata.feature_flags`).

Prérequis:
- Deno installé localement
- Variables d'environnement:
  - `SUPABASE_URL`
  - `SUPABASE_SERVICE_ROLE_KEY` (clé service-role — ne pas exposer côté client)

Commande:

```powershell
# Windows PowerShell
$env:SUPABASE_URL="https://<project>.supabase.co";
$env:SUPABASE_SERVICE_ROLE_KEY="<service_role_key>";
deno run --allow-read --allow-env --allow-net scripts/sync_pricing_registry.ts
```

Remarques:
- Idempotent: ré-exécutable sans doublon.
- Utilise `upsert(..., onConflict: "code")`.
- Met à jour/insère `name`, `kind`, `price_cents`, `metadata.category`, `metadata.feature_flags`.

