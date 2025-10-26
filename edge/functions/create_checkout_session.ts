
import { serve } from "https://deno.land/std@0.224.0/http/server.ts";
import Stripe from "stripe";
import { CONFIG } from "./_shared/config.ts";
import { supabaseAdmin } from "./_shared/supabase.ts";

interface CheckoutPayload {
  orgId?: string;
  moduleCode?: string;
  successUrl?: string;
  cancelUrl?: string;
}

const stripe = new Stripe(CONFIG.stripeSecretKey || "sk_test_simulated", {
  apiVersion: "2024-06-20",
});

serve(async (req) => {
  if (req.method !== "POST") {
    return json({ status: "error", message: "Method Not Allowed" }, 405);
  }

  const body = (await req.json().catch(() => null)) as CheckoutPayload | null;
  const { orgId, moduleCode, successUrl, cancelUrl } = body ?? {};

  if (!orgId || !moduleCode || !successUrl || !cancelUrl) {
    return json({ status: "error", message: "Missing parameters" }, 400);
  }

  if (!CONFIG.supabaseServiceRoleKey || CONFIG.simulation) {
    const sessionId = `sess_test_${crypto.randomUUID()}`;
    console.log("Simulated checkout session", { orgId, moduleCode, sessionId });
    return json({
      status: "ok",
      message: "simulated",
      data: {
        sessionId,
        url: `${successUrl}?session_id=${sessionId}`,
      },
    });
  }

  try {
    const price = await findPriceForModule(moduleCode);
    const session = await stripe.checkout.sessions.create({
      mode: "subscription",
      success_url: successUrl,
      cancel_url: cancelUrl,
      line_items: [{ price, quantity: 1 }],
      metadata: { org_id: orgId, module_code: moduleCode },
    });

    await ensureBillingLink(orgId, session.customer as string | undefined);

    return json({
      status: "ok",
      message: "created",
      data: {
        sessionId: session.id,
        url: session.url,
      },
    });
  } catch (error) {
    console.error("Checkout session error", error);
    return json({ status: "error", message: "stripe-error", data: { error: String(error) } }, 500);
  }
});

async function findPriceForModule(moduleCode: string) {
  // In simulation, returning a fake price id
  if (!supabaseAdmin) return "price_simulated";

  const { data, error } = await supabaseAdmin
    .from("modules")
    .select("metadata")
    .eq("code", moduleCode)
    .maybeSingle();
  if (error || !data) throw new Error("Module not found");
  return data.metadata?.price_id ?? "price_simulated";
}

async function ensureBillingLink(orgId: string, customerId?: string) {
  if (!supabaseAdmin || !customerId) return;
  await supabaseAdmin.from("billing_links").upsert({
    org_id: orgId,
    stripe_customer_id: customerId,
    status: "pending",
    updated_at: new Date().toISOString(),
  }, { onConflict: "org_id" });
}

function json(payload: unknown, status = 200): Response {
  return new Response(JSON.stringify(payload), {
    status,
    headers: { "Content-Type": "application/json" },
  });
}
