// deno run --allow-read --allow-env --allow-net scripts/sync_pricing_registry.ts
// Sync billing/pricing.json into public.modules (price_cents, metadata.category, metadata.feature_flags)

import { createClient } from "https://cdn.jsdelivr.net/npm/@supabase/supabase-js@2.46.0/+esm";

interface PricingModule {
  code: string;
  name: string;
  price_cents: number;
  free?: boolean;
  category?: string;
  kind?: string;
  feature_flags?: string[];
}

interface PricingRegistryV2 {
  currency?: string;
  pack_pricing?: {
    pack_size: number;
    pack_price_eur: number;
    single_price_eur: number;
  };
  plans?: unknown[];
  modules: PricingModule[];
}

function assertEnv(name: string): string {
  const v = Deno.env.get(name);
  if (!v) throw new Error(`Missing env ${name}`);
  return v;
}

function sleep(ms: number) { return new Promise((r) => setTimeout(r, ms)); }

async function main() {
  const SUPABASE_URL = assertEnv("SUPABASE_URL");
  const SUPABASE_SERVICE_ROLE_KEY = assertEnv("SUPABASE_SERVICE_ROLE_KEY");

  const registryPath = new URL("../billing/pricing.json", import.meta.url);
  const text = await Deno.readTextFile(registryPath);
  const registry = JSON.parse(text) as PricingRegistryV2;

  if (!Array.isArray(registry.modules) || registry.modules.length === 0) {
    throw new Error("pricing.json: modules is empty");
  }

  const admin = createClient(SUPABASE_URL, SUPABASE_SERVICE_ROLE_KEY, {
    auth: { persistSession: false },
    global: { headers: { "X-Client-Info": "pricing-sync/1.0" } },
  });

  let updated = 0;
  let inserted = 0;

  for (const m of registry.modules) {
    const code = m.code?.trim();
    if (!code) continue;
    const name = m.name ?? code;
    const price_cents = Number.isFinite(m.price_cents) ? Math.max(0, Math.trunc(m.price_cents)) : 0;
    const kind = m.kind ?? "micro";
    const category = m.category ?? null;
    const feature_flags = Array.isArray(m.feature_flags) ? m.feature_flags : [];

    // Ensure the module exists or upsert with latest values
    const metadata: Record<string, unknown> = {};
    if (category) metadata.category = category;
    if (feature_flags.length > 0) metadata.feature_flags = feature_flags;

    const { data, error } = await admin
      .from("modules")
      .upsert({ code, name, kind, price_cents, metadata }, { onConflict: "code" })
      .select("id, code, name");

    if (error) {
      console.error("Upsert failed", code, error.message);
      throw error;
    }

    // Heuristic: if record already existed, Supabase returns row(s); we count as updated/inserted equally
    if (data && data.length > 0) {
      // We can't easily distinguish inserted vs updated without a prior lookup; count as updated for simplicity
      updated++;
    } else {
      inserted++;
    }

    // Be gentle on API rate limits
    await sleep(50);
  }

  console.log(`Sync complete. Updated: ${updated}, Inserted (approx): ${inserted}`);
}

if (import.meta.main) {
  main().catch((e) => {
    console.error("Sync failed:", e);
    Deno.exit(1);
  });
}
