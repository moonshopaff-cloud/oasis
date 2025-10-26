import { serve } from "https://deno.land/std@0.224.0/http/server.ts";
import { CONFIG } from "./_shared/config.ts";
import { supabaseAdmin } from "./_shared/supabase.ts";

interface MarketplacePayload {
  orgId?: string;
  moduleCode?: string;
  action?: string;
}

serve(async (req) => {
  if (req.method !== "POST") {
    return json({ status: "error", message: "Method Not Allowed" }, 405);
  }

  const payload = (await req.json().catch(() => null)) as MarketplacePayload | null;
  const orgId = payload?.orgId;
  const moduleCode = payload?.moduleCode;
  const action = (payload?.action ?? "activate").toLowerCase();

  if (!orgId || !moduleCode) {
    return json({ status: "error", message: "Missing parameters" }, 400);
  }

  if (!supabaseAdmin) {
    console.log("Simulated marketplace activation", { orgId, moduleCode, action });
    return json({ status: "ok", message: "simulated", data: { orgId, moduleCode, action } });
  }

  const { data: module, error: moduleError } = await supabaseAdmin
    .from("modules")
    .select("id, metadata")
    .eq("code", moduleCode)
    .maybeSingle();

  if (moduleError) {
    console.error("Module lookup failed", moduleError);
    return json({ status: "error", message: "module-error", data: { error: String(moduleError) } }, 500);
  }

  if (!module) {
    return json({ status: "error", message: "Module not found" }, 404);
  }

  if (action === "activate") {
    const { error: upsertError } = await supabaseAdmin
      .from("organisation_modules")
      .upsert({
        org_id: orgId,
        module_id: module.id,
        status: "active",
        activated_at: new Date().toISOString(),
        deactivated_at: null,
      }, { onConflict: "org_id,module_id" });

    if (upsertError) {
      console.error("Module activation failed", upsertError);
      return json({ status: "error", message: "activation-failed", data: { error: String(upsertError) } }, 500);
    }

    await toggleFeatureFlags(orgId, module.metadata, true);
    return json({ status: "ok", message: "activated", data: { orgId, moduleCode } });
  }

  const { error: deactivateError } = await supabaseAdmin
    .from("organisation_modules")
    .update({
      status: "inactive",
      deactivated_at: new Date().toISOString(),
    })
    .eq("org_id", orgId)
    .eq("module_id", module.id);

  if (deactivateError) {
    console.error("Module deactivation failed", deactivateError);
    return json({ status: "error", message: "deactivation-failed", data: { error: String(deactivateError) } }, 500);
  }

  await toggleFeatureFlags(orgId, module.metadata, false);
  return json({ status: "ok", message: "deactivated", data: { orgId, moduleCode } });
});

async function toggleFeatureFlags(orgId: string, metadata: unknown, enabled: boolean) {
  if (!supabaseAdmin) return;
  const flags = Array.isArray((metadata as Record<string, unknown>)?.feature_flags)
    ? (metadata as Record<string, unknown>).feature_flags as string[]
    : [];

  if (flags.length === 0) return;

  await supabaseAdmin.from("features_flags").upsert(
    flags.map((flag) => ({
      org_id: orgId,
      flag,
      value: { enabled },
      updated_at: new Date().toISOString(),
    })),
    { onConflict: "org_id,flag" },
  );
}

function json(payload: unknown, status = 200): Response {
  return new Response(JSON.stringify(payload), {
    status,
    headers: { "Content-Type": "application/json" },
  });
}

