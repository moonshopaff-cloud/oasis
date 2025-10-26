// supabase/functions/issue-license/index.ts
import "jsr:@supabase/functions-js/edge-runtime.d.ts";
import { createClient } from "https://esm.sh/@supabase/supabase-js@2";
const licenseSecret = Deno.env.get("OASIS_AI_LICENSE_SECRET") ?? "dev_secret";

async function sign(secret: string, payload: any): Promise<string> {
  const data = JSON.stringify(payload);
  const enc = new TextEncoder().encode(data);
  const key = await crypto.subtle.importKey("raw", new TextEncoder().encode(secret), { name: "HMAC", hash: "SHA-256" }, false, ["sign"]);
  const sigBuf = await crypto.subtle.sign("HMAC", key, enc);
  return Array.from(new Uint8Array(sigBuf)).map(b => b.toString(16).padStart(2,"0")).join("");
}

Deno.serve(async (req) => {
  if (req.method !== "POST") return new Response("Method not allowed", { status: 405 });
  const { user_id, company_id, modules, ttl_days } = await req.json();
  if (!user_id || !company_id || !Array.isArray(modules) || modules.length === 0) {
    return new Response(JSON.stringify({ error: "invalid_payload" }), { status: 400 });
  }
  if (modules.length % 2 !== 0) {
    return new Response(JSON.stringify({ error: "modules_must_be_in_pairs" }), { status: 400 });
  }
  const exp = ttl_days ? Math.floor(Date.now()/1000) + ttl_days*86400 : null;
  const payload = { company_id, modules: [...modules].sort(), exp };
  const s = await sign(licenseSecret, payload);
  const token = JSON.stringify({ p: payload, s });

  const supabase = createClient(Deno.env.get("SUPABASE_URL")!, Deno.env.get("SUPABASE_ANON_KEY")!);
  await supabase.from("ai_licenses").insert({ user_id, company_id, modules, valid_until: ttl_days ? new Date(Date.now()+ttl_days*86400*1000).toISOString() : null, status: "active" });

  return new Response(JSON.stringify({ token }), { headers: { "Content-Type": "application/json" } });
});
