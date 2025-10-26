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

    const body = req.method === "GET" ? null : await req.json().catch(() => null);
    const requested: string[] | null = Array.isArray(body?.items) ? body.items as string[] : null;

    let items: string[] = [];
    if (requested && requested.length > 0) {
      items = requested;
    } else {
      const { data } = await client
        .from("modules_cart")
        .select("items")
        .order("created_at", { ascending: false })
        .limit(1)
        .single();
      items = (data?.items ?? []) as string[];
    }

    if (!Array.isArray(items) || items.length === 0) {
      return new Response(JSON.stringify({ count: 0, total_eur: 0 }), {
        headers: { "content-type": "application/json" },
      });
    }

    const { data: mods, error: e1 } = await client
      .from("modules")
      .select("code, price_cents")
      .in("code", items);

    if (e1) {
      return new Response(JSON.stringify({ error: String(e1) }), { status: 500 });
    }

    const chargeableCount = (mods ?? []).filter((m: any) => (m?.price_cents ?? 0) > 0).length;
    const total = priceFor(chargeableCount);

    return new Response(JSON.stringify({ count: chargeableCount, total_eur: total }), {
      headers: { "content-type": "application/json" },
    });
  } catch (e) {
    return new Response(JSON.stringify({ error: String(e) }), { status: 500 });
  }
});
