# Pricing Registry (billing/pricing.json)

This document defines the structure of `billing/pricing.json` and how it drives module pricing, plans, and feature flags across Oasis.

## Goals

- Single source of truth for module pricing (`price_cents`) and freemium status
- Declare plans (entitlements + quotas) without hardcoding in code
- Keep UI pack rule consistent (6 modules = 50€ / month, else 10€ / module) via config
- Map modules to feature flags to toggle functionality on activation

## JSON Schema (v2)

```jsonc
{
  "currency": "EUR",
  "pack_pricing": {
    "pack_size": 6,
    "pack_price_eur": 50,
    "single_price_eur": 10
  },
  "plans": [
    {
      "code": "free",
      "name": "Free",
      "entitlements": ["ai_copilot", "catalog"],
      "quotas": { "ai_tokens_per_month": 0, "team_members": 2 }
    }
  ],
  "modules": [
    {
      "code": "ai_copilot",
      "name": "Copilot IA",
      "price_cents": 0,          // 0 => freemium
      "free": true,              // explicit for clarity (optional if price_cents == 0)
      "category": "Intelligence Artificielle",
      "kind": "micro|core",
      "feature_flags": ["ai:copilot"]
    }
  ]
}
```

Notes:
- `price_cents > 0` => module payant; `0` => gratuit.
- `kind` is informational (`core` vs `micro`) and may inform UI grouping.
- `feature_flags` enables automatic toggling on activation (see `marketplace_activate.ts`).

## Validation

- All `modules[].code` must match existing `public.modules.code` (or be inserted by migration/seed).
- `price_cents` must be a non-negative integer (cents).
- Plans:
  - `entitlements[]` must reference valid `modules[].code`.
  - `quotas` keys are free-form but should be documented for consumers.

## Migration outline

1. Ensure modules exist in `public.modules` (insert if missing with a sensible `kind` and `name`).
2. For each entry in `pricing.json.modules`:
   - Update `public.modules.price_cents = price_cents`.
   - Upsert `metadata.category = category`.
   - Optionally persist `feature_flags` in `metadata.feature_flags` for future toggles.
3. Keep a lightweight admin endpoint or script to re-apply the registry (idempotent).

### Implementation options

- Admin Script (recommended for CI):
  - A small Deno/Node script reads `billing/pricing.json` and updates Supabase (service role).
  - Pros: easy to run in CI; clear logs; no need to redeploy functions to sync data.

- Edge Function (on-demand):
  - A secure admin-only function (`sync_pricing_registry`) imports a baked copy of `pricing.json` and applies updates.
  - Pros: can be triggered manually; Cons: must package JSON inside the function folder.

## UI integration

- Pack rule already applied in UI and Edge (`cart_pricing_v2` / `checkout_modules_v2`). Consider reading the pack config from this file for consistency.
- In the future, the Marketplace UI may display `price_cents` from DB directly (after sync) or via a function that merges DB + registry.

## Security considerations

- Any sync that modifies pricing must be restricted to admins/service role.
- Avoid client-side trust of `pricing.json`; UI should display pricing derived from DB or a trusted function.

## Next steps

- Add a CI script to sync `billing/pricing.json` to `public.modules`.
- Optionally add an admin function for ad-hoc sync.
- Gradually remove legacy tables (`modules_registry`, `modules_installed`) once everything points to `modules` / `organisation_modules`.
