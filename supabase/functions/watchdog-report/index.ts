// supabase/functions/watchdog-report/index.ts
import "jsr:@supabase/functions-js/edge-runtime.d.ts";
import { createClient } from "https://esm.sh/@supabase/supabase-js@2";

Deno.serve(async (req) => {
  if (req.method !== "POST") return new Response("Method not allowed", { status: 405 });
  const { company_id, summary, recommendations } = await req.json();
  if (!company_id || !summary) return new Response(JSON.stringify({ error: "invalid_payload" }), { status: 400 });
  const supabase = createClient(Deno.env.get("SUPABASE_URL")!, Deno.env.get("SUPABASE_ANON_KEY")!);
  const { error } = await supabase.from("ai_watchdog_reports").insert({ company_id, summary, recommendations: recommendations ?? [] });
  if (error) return new Response(JSON.stringify({ error: error.message }), { status: 500 });
  return new Response(JSON.stringify({ ok: true }), { headers: { "Content-Type": "application/json" } });
});
