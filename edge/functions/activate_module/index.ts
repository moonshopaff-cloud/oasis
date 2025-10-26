import { serve } from "https://deno.land/std@0.224.0/http/server.ts";
serve(async (req) => {
  try {
    // @ts-ignore
    const client = (req as any).supabaseClient;
    const body = await req.json();
    const { module_key } = body;
    if (!module_key) return new Response(JSON.stringify({ error: "module_key required" }), { status: 400 });
    const { data: reg, error: e1 } = await client.from("modules_registry").select("key").eq("key", module_key).single();
    if (e1 || !reg) return new Response(JSON.stringify({ error: "Unknown module" }), { status: 404 });
    const { data, error } = await client.from("modules_installed").upsert({ module_key }, { onConflict: "company_id,module_key" }).select("*").single();
    if (error) return new Response(JSON.stringify({ error: error.message }), { status: 500 });
    return new Response(JSON.stringify({ installed: data }), { headers: { "content-type": "application/json" }});
  } catch (e) { return new Response(JSON.stringify({ error: String(e) }), { status: 500 }); }
});