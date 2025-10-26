import { serve } from "https://deno.land/std@0.224.0/http/server.ts";
import { supabaseAdmin } from "./_shared/supabase.ts";

interface DeletePayload {
  orgId?: string;
  userId?: string;
}

serve(async (req) => {
  if (req.method !== "POST") {
    return json({ status: "error", message: "Method Not Allowed" }, 405);
  }

  const payload = (await req.json().catch(() => null)) as DeletePayload | null;
  const orgId = payload?.orgId;
  const userId = payload?.userId;

  if (!orgId || !userId) {
    return json({ status: "error", message: "Missing parameters" }, 400);
  }

  if (!supabaseAdmin) {
    console.log("Simulated anonymisation", { orgId, userId });
    return json({ status: "ok", message: "simulated", data: { orgId, userId } });
  }

  try {
    await supabaseAdmin.from("users_profiles").upsert({
      user_id: userId,
      display_name: null,
      locale: null,
      avatar_url: null,
      updated_at: new Date().toISOString(),
    });

    await supabaseAdmin.from("org_members").update({
      status: "suspended",
      updated_at: new Date().toISOString(),
    }).eq("org_id", orgId).eq("user_id", userId);

    await supabaseAdmin.from("user_consents").update({
      consent_marketing: false,
      consent_rgpd: false,
      consent_ai: false,
      updated_at: new Date().toISOString(),
    }).eq("org_id", orgId).eq("user_id", userId);

    return json({ status: "ok", message: "anonymised", data: { orgId, userId } });
  } catch (error) {
    console.error("Anonymisation failed", error);
    return json({ status: "error", message: "anonymisation-failed", data: { error: String(error) } }, 500);
  }
});

function json(payload: unknown, status = 200): Response {
  return new Response(JSON.stringify(payload), {
    status,
    headers: { "Content-Type": "application/json" },
  });
}
