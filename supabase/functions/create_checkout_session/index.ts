import { serve } from "https://deno.land/std@0.224.0/http/server.ts";

interface CheckoutPayload {
  orgId?: string;
  moduleCode?: string;
  successUrl?: string;
  cancelUrl?: string;
}

// Check if we're in production (has STRIPE_SECRET_KEY set)
const STRIPE_SECRET_KEY = Deno.env.get("STRIPE_SECRET_KEY");
const IS_PRODUCTION = STRIPE_SECRET_KEY && STRIPE_SECRET_KEY !== "sk_test_simulated" && STRIPE_SECRET_KEY !== "";

serve(async (req) => {
  if (req.method !== "POST") {
    return json({ status: "error", message: "Method Not Allowed" }, 405);
  }

  const body = (await req.json().catch(() => null)) as CheckoutPayload | null;
  const { orgId, moduleCode, successUrl, cancelUrl } = body ?? {};

  if (!orgId || !moduleCode || !successUrl || !cancelUrl) {
    return json({ status: "error", message: "Missing parameters" }, 400);
  }

  // En mode simulation (development local) - always use simulated mode for now
  if (!IS_PRODUCTION) {
    const sessionId = `sess_test_${crypto.randomUUID()}`;
    console.log("[create_checkout_session] Simulated mode", { orgId, moduleCode, sessionId });

    const response = json({
      status: "ok",
      message: "simulated",
      data: {
        sessionId,
        url: `${successUrl}?session_id=${sessionId}&simulated=true`,
      },
    });

    console.log("[create_checkout_session] Returning response");
    return response;
  }

  // En mode production, intégration Stripe réelle
  console.log("[create_checkout_session] Production mode - Stripe integration needed");
  return json({
    status: "error",
    message: "Production Stripe integration not yet configured",
  }, 501);
});

function json(payload: unknown, status = 200): Response {
  return new Response(JSON.stringify(payload), {
    status,
    headers: { "Content-Type": "application/json" },
  });
}
