import { serve } from "https://deno.land/std@0.224.0/http/server.ts";

function priceFor(count: number): number {
  const packs = Math.floor(count / 6);
  const rest = count % 6;
  return packs * 50 + rest * 10;
}

serve(async (req) => {
  try {
    const body = req.method === "GET" ? null : await req.json();
    const items: string[] = body?.items ?? [];

    console.log("[cart_pricing] Processing items:", items);

    // Pour l'instant, on considère tous les modules comme payants
    // TODO: Filtrer les modules freemium en interrogeant modules_registry
    const total = priceFor(items.length);

    console.log("[cart_pricing] Total for", items.length, "items:", total, "EUR");

    return new Response(
      JSON.stringify({
        count: items.length,
        total_eur: total
      }),
      {
        headers: { "content-type": "application/json" },
        status: 200
      }
    );
  } catch (e) {
    console.error("[cart_pricing] Error:", e);
    return new Response(
      JSON.stringify({ error: String(e) }),
      { status: 500, headers: { "content-type": "application/json" } }
    );
  }
});
