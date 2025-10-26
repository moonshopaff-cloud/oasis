import { serve } from "https://deno.land/std@0.224.0/http/server.ts";
serve(async (req) => {
  const url = new URL(req.url);
  const category = url.searchParams.get("category") ?? undefined;
  const q = (url.searchParams.get("q") || "").toLowerCase();
  // @ts-ignore
  const client = (req as any).supabaseClient;
  const { data, error } = await client.from("modules_registry").select("*").order("label", { ascending: true });
  if (error) return new Response(JSON.stringify({ error: error.message }), { status: 500 });
  const filtered = data.filter((m: any) => {
    const okCat = category ? m.category === category : true;
    const okQ = q ? (m.label.toLowerCase().includes(q) || m.key.includes(q)) : true;
    return okCat && okQ;
  });
  return new Response(JSON.stringify({ modules: filtered }), { headers: { "content-type": "application/json" } });
});