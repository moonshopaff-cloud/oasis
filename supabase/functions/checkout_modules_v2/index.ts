import { serve } from "https://deno.land/std@0.224.0/http/server.ts";

function priceFor(count: number): number {
  const packs = Math.floor(count / 6);
  const rest = count % 6;
  return packs * 50 + rest * 10;
}

serve(async (req: Request) => {
  try {
    // @ts-ignore Supabase client injected by Edge runtime
    const client = (req as any).supabaseClient;

    const body = await req.json().catch(() => null) as { items?: unknown; orgId?: unknown } | null;
    const items = (Array.isArray(body?.items) ? body!.items : []) as string[];
    const orgId = typeof body?.orgId === "string" ? (body!.orgId as string) : null;

    if (!orgId) {
      return new Response(JSON.stringify({ error: "orgId required" }), { status: 400 });
    }
    if (!Array.isArray(items) || items.length === 0) {
      return new Response(JSON.stringify({ error: "No items" }), { status: 400 });
    }

    const { data: mods, error: e1 } = await client
      .from("modules")
      .select("id, code, price_cents")
      .in("code", items);

    if (e1) {
      return new Response(JSON.stringify({ error: String(e1) }), { status: 500 });
    }

    const modules = (mods ?? []) as Array<{ id: string; code: string; price_cents: number | null }>;
    const chargeable = modules.filter((m) => (m.price_cents ?? 0) > 0);
    const total = priceFor(chargeable.length);

    for (const m of modules) {
      const up = await client
        .from("organisation_modules")
        .upsert(
          {
            org_id: orgId,
            module_id: m.id,
            status: "active",
            activated_at: new Date().toISOString(),
            deactivated_at: null,
          },
          { onConflict: "org_id,module_id" },
        );
      if (up.error) {
        return new Response(JSON.stringify({ error: String(up.error) }), { status: 500 });
      }
    }

    return new Response(
      JSON.stringify({ ok: true, charged_eur: total, activated: modules.map((m) => m.code) }),
      { headers: { "content-type": "application/json" } },
    );
  } catch (e) {
    return new Response(JSON.stringify({ error: String(e) }), { status: 500 });
  }
});
