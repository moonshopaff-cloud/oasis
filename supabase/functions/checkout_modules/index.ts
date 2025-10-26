import { serve } from "https://deno.land/std@0.224.0/http/server.ts";
import { createClient } from "https://esm.sh/@supabase/supabase-js@2.39.7";

interface CheckoutPayload {
  items?: string[];
  orgId?: string;
  metadata?: Record<string, unknown>;
}

function priceFor(count: number): number {
  const packs = Math.floor(count / 6);
  const rest = count % 6;
  return packs * 50 + rest * 10;
}

// Create client with local credentials
const SUPABASE_URL = Deno.env.get("SUPABASE_URL") || "http://127.0.0.1:8000";
const SERVICE_ROLE_KEY = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY") ||
  "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZS1kZW1vIiwicm9sZSI6InNlcnZpY2Vfcm9sZSIsImV4cCI6MTk4MzgxMjk5Nn0.EGIM96RAZx35lJzdJsyH-qQwv8Hdp7fsn3W0YpN81IU";

const supabaseAdmin = createClient(SUPABASE_URL, SERVICE_ROLE_KEY, {
  auth: { persistSession: false },
});

serve(async (req) => {
  if (req.method !== "POST") {
    return json({ status: "error", message: "Method Not Allowed" }, 405);
  }

  const payload = (await req.json().catch(() => null)) as CheckoutPayload | null;
  const items = Array.isArray(payload?.items)
    ? payload!.items!.filter((item): item is string => typeof item === "string" && item.trim().length > 0)
    : [];

  if (items.length === 0) {
    return json({ status: "error", message: "Aucun module sélectionné." }, 400);
  }

  const baseTotal = priceFor(items.length);

  console.log("[checkout_modules] Processing checkout for items:", items);

  const { data: modules, error } = await supabaseAdmin
    .from("modules")
    .select("code, name, price_cents, metadata")
    .in("code", items);

  if (error) {
    console.error("checkout_modules: modules lookup failed", error);
    return json(
      {
        status: "error",
        message: "module-lookup-failed",
        data: { error: String(error) },
      },
      500,
    );
  }

  const lineItems = (modules ?? []).map((module) => ({
    code: module.code,
    name: module.name,
    price_cents: module.price_cents ?? 0,
    metadata: module.metadata ?? {},
  }));

  const explicitTotalCents = lineItems.reduce((acc, module) => acc + (module.price_cents ?? 0), 0);
  const finalTotalCents = explicitTotalCents > 0 ? explicitTotalCents : Math.round(baseTotal * 100);

  return json({
    status: "ok",
    message: "checkout-ready",
    data: {
      total_cents: finalTotalCents,
      total_eur: finalTotalCents / 100,
      items: lineItems,
      orgId: payload?.orgId ?? null,
      metadata: payload?.metadata ?? {},
    },
  });
});

function json(payload: unknown, status = 200): Response {
  return new Response(JSON.stringify(payload), {
    status,
    headers: { "Content-Type": "application/json" },
  });
}
