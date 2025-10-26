
import { serve } from "https://deno.land/std@0.224.0/http/server.ts";
import { supabaseAdmin } from "./_shared/supabase.ts";

interface ExportPayload {
  orgId?: string;
  userId?: string;
}

serve(async (req) => {
  if (req.method !== "POST") {
    return json({ status: "error", message: "Method Not Allowed" }, 405);
  }

  const payload = (await req.json().catch(() => null)) as ExportPayload | null;
  const orgId = payload?.orgId;
  const userId = payload?.userId;

  if (!orgId || !userId) {
    return json({ status: "error", message: "Missing parameters" }, 400);
  }

  if (!supabaseAdmin) {
    const simulated = btoa(JSON.stringify({ organisation: orgId, user: userId, simulated: true }));
    console.log("Simulated RGPD export", { orgId, userId });
    return json({
      status: "ok",
      message: "simulated",
      data: {
        archive: simulated,
      },
    });
  }

  try {
    const { data, error } = await supabaseAdmin.rpc("fn_rgpd_export", {
      p_org_id: orgId,
      p_user_id: userId,
    });
    if (error) {
      throw error;
    }
    const archive = btoa(JSON.stringify(data ?? {}));

    await supabaseAdmin
      .from("rgpd_requests")
      .insert({
        org_id: orgId,
        user_id: userId,
        request_type: "export",
        status: "completed",
        result_url: `data:application/json;base64,${archive}`,
        processed_at: new Date().toISOString(),
      });

    return json({
      status: "ok",
      message: "exported",
      data: {
        archive,
      },
    });
  } catch (error) {
    console.error("RGPD export failed", error);
    return json({ status: "error", message: "export-failed", data: { error: String(error) } }, 500);
  }
});

function json(payload: unknown, status = 200): Response {
  return new Response(JSON.stringify(payload), {
    status,
    headers: { "Content-Type": "application/json" },
  });
}

