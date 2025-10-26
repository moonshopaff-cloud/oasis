import { serve } from "https://deno.land/std@0.224.0/http/server.ts";
import { CONFIG } from "./_shared/config.ts";
import { supabaseAdmin } from "./_shared/supabase.ts";

interface AiPayload {
  prompt: string;
  model?: string;
  context?: unknown;
  orgId?: string;
  userId?: string;
  requiresValidation?: boolean;
}

const SIMULATED_REPLY = "Simulation Ollama rÃ©ussie";

serve(async (req) => {
  if (req.method !== "POST") {
    return json({ status: "error", message: "Method Not Allowed" }, 405);
  }

  const payload = (await req.json().catch(() => null)) as AiPayload | null;
  if (!payload?.prompt) {
    return json({ status: "error", message: "Missing prompt" }, 400);
  }

  const model = payload.model ?? "mistral";
  const orgId = payload.orgId;
  const userId = payload.userId;
  const requiresValidation = Boolean(payload.requiresValidation);
  const context = payload.context;

  if (CONFIG.simulation || CONFIG.supabaseUrl === "demo") {
    console.log("Simulated AI response", { model, prompt: payload.prompt });
    await logInteraction(orgId, userId, payload.prompt, SIMULATED_REPLY, requiresValidation);
    return json({
      status: "ok",
      message: "AI simulated",
      data: { reply: SIMULATED_REPLY, model },
    });
  }

  try {
    const response = await fetch(`${CONFIG.supabaseUrl}/api/generate`, {
      method: "POST",
      headers: { "Content-Type": "application/json" },
      body: JSON.stringify({
        model,
        prompt: payload.prompt,
        stream: false,
        context,
      }),
    });

    if (!response.ok) {
      throw new Error(`Ollama responded ${response.status}`);
    }

    const data = await response.json();
    const reply = data.response ?? SIMULATED_REPLY;
    await logInteraction(orgId, userId, payload.prompt, reply, requiresValidation, data);

    return json({
      status: "ok",
      message: "AI response",
      data: { reply, model },
    });
  } catch (error) {
    console.error("AI proxy error", error);
    await logInteraction(orgId, userId, payload.prompt, SIMULATED_REPLY, requiresValidation, {
      error: String(error),
    });
    return json({
      status: "ok",
      message: "AI simulated",
      data: { reply: SIMULATED_REPLY, model },
    });
  }
});

async function logInteraction(
  orgId: string | undefined,
  userId: string | undefined,
  prompt: string,
  reply: string,
  requiresValidation: boolean,
  raw?: unknown,
) {
  if (!orgId || !supabaseAdmin) return;

  await supabaseAdmin.from("ai_logs").insert({
    org_id: orgId,
    user_id: userId ?? null,
    prompt,
    response: { reply, raw },
    status: requiresValidation ? "suggested" : "approved",
    requires_validation: requiresValidation,
  });
}

function json(payload: unknown, status = 200): Response {
  return new Response(JSON.stringify(payload), {
    status,
    headers: { "Content-Type": "application/json" },
  });
}

