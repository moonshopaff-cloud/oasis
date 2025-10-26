import { serve } from "https://deno.land/std@0.224.0/http/server.ts";
function priceFor(count: number): number { const packs = Math.floor(count / 6); const rest = count % 6; return packs * 50 + rest * 10; }
serve(async (req) => {
  try {
    // @ts-ignore
    const client = (req as any).supabaseClient;
    const body = await req.json();
    const items: string[] = body?.items ?? [];
    if (!Array.isArray(items) || items.length === 0) return new Response(JSON.stringify({ error: "No items" }), { status: 400 });
    const { data: reg } = await client.from("modules_registry").select("key,is_freemium");
    const chargeable = new Set((reg ?? []).filter((m: any) => !m.is_freemium).map((m: any) => m.key));
    const filtered = items.filter(k => chargeable.has(k));
    const total = priceFor(filtered.length);
    for (const k of items) { await client.from("modules_installed").upsert({ module_key: k }, { onConflict: "company_id,module_key" }); }
    return new Response(JSON.stringify({ ok: true, charged_eur: total, activated: items }), { headers: { "content-type": "application/json" } });
  } catch (e) { return new Response(JSON.stringify({ error: String(e) }), { status: 500 }); }
});