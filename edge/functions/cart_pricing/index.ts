import { serve } from "https://deno.land/std@0.224.0/http/server.ts";
function priceFor(count: number): number { const packs = Math.floor(count / 6); const rest = count % 6; return packs * 50 + rest * 10; }
serve(async (req) => {
  try {
    // @ts-ignore
    const client = (req as any).supabaseClient;
    const body = req.method === "GET" ? null : await req.json();
    const requested: string[] | null = body?.items ?? null;
    let items: string[] = [];
    if (requested) items = requested; else {
      const { data } = await client.from("modules_cart").select("items").order("created_at", { ascending: false }).limit(1).single();
      items = data?.items ?? [];
    }
    const { data: reg } = await client.from("modules_registry").select("key,is_freemium");
    const chargeable = new Set((reg ?? []).filter((m: any) => !m.is_freemium).map((m: any) => m.key));
    const filtered = items.filter(k => chargeable.has(k));
    const total = priceFor(filtered.length);
    return new Response(JSON.stringify({ count: filtered.length, total_eur: total }), { headers: { "content-type": "application/json" } });
  } catch (e) { return new Response(JSON.stringify({ error: String(e) }), { status: 500 }); }
});