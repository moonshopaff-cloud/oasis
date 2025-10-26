import { serve } from "https://deno.land/std@0.224.0/http/server.ts";
import Stripe from "stripe";
import { CONFIG } from "./_shared/config.ts";
import { supabaseAdmin } from "./_shared/supabase.ts";

const stripe = new Stripe(CONFIG.stripeSecretKey || "sk_test_simulated", {
  apiVersion: "2024-06-20",
});

interface SimulatedEvent {
  type: string;
  data: Record<string, unknown>;
}

serve(async (req) => {
  if (req.method !== "POST") {
    return json({ status: "error", message: "Method Not Allowed" }, 405);
  }

  const rawBody = await req.text();

  if (CONFIG.simulation || !CONFIG.stripeWebhookSecret) {
    return simulate(rawBody);
  }

  const signature = req.headers.get("stripe-signature");
  if (!signature) {
    return json({ status: "error", message: "Missing signature" }, 400);
  }

  try {
    const event = await stripe.webhooks.constructEventAsync(
      rawBody,
      signature,
      CONFIG.stripeWebhookSecret,
    );

    await handleEvent(event);

    return json({ status: "ok", message: "processed", data: { type: event.type } });
  } catch (error) {
    console.error("stripe_webhook error", error);
    return json({ status: "error", message: "stripe-error", data: { error: String(error) } }, 500);
  }
});

async function handleEvent(event: Stripe.Event) {
  switch (event.type) {
    case "invoice.paid":
      await syncInvoiceStatus(event.data.object as Stripe.Invoice, "paid");
      break;
    case "invoice.payment_failed":
      await syncInvoiceStatus(event.data.object as Stripe.Invoice, "payment_failed");
      break;
    case "customer.subscription.updated":
    case "customer.subscription.created":
      await syncSubscription(event.data.object as Stripe.Subscription, true);
      break;
    case "customer.subscription.deleted":
      await syncSubscription(event.data.object as Stripe.Subscription, false);
      break;
    default:
      console.log("Unhandled Stripe event", event.type);
  }
}

async function syncInvoiceStatus(invoice: Stripe.Invoice, status: string) {
  const documentId = invoice.metadata?.document_id;
  const orgId = invoice.metadata?.org_id;
  if (!documentId || !orgId || !supabaseAdmin) {
    console.log("Simulated invoice status update", { status, documentId, orgId });
    return;
  }
  await supabaseAdmin
    .from("documents")
    .update({
      status,
      meta: { ...invoice.metadata, stripe_invoice_id: invoice.id, hosted_invoice_url: invoice.hosted_invoice_url ?? null },
      updated_at: new Date().toISOString(),
    })
    .eq("id", documentId)
    .eq("org_id", orgId);
}

async function syncSubscription(subscription: Stripe.Subscription, active: boolean) {
  const orgId = subscription.metadata?.org_id;
  if (!orgId || !supabaseAdmin) {
    console.log("Simulated subscription sync", { orgId, active });
    return;
  }
  const codes = subscription.items.data
    .map((item) => item.price?.metadata?.module_code)
    .filter((code): code is string => Boolean(code));
  const { data: modules } = await supabaseAdmin
    .from("modules")
    .select("id, code")
    .in("code", codes);
  if (!modules) return;
  const upserts = modules.map((mod) => ({
    org_id: orgId,
    module_id: mod.id,
    status: active ? "active" : "inactive",
    activated_at: active ? new Date().toISOString() : null,
    deactivated_at: active ? null : new Date().toISOString(),
  }));
  await supabaseAdmin.from("organisation_modules").upsert(upserts, { onConflict: "org_id,module_id" });

  const { data: current } = await supabaseAdmin
    .from("organisation_modules")
    .select("id, module_id")
    .eq("org_id", orgId)
    .eq("status", "active");

  const activeSet = new Set(upserts.filter((u) => u.status === "active").map((u) => u.module_id));
  for (const row of current ?? []) {
    if (!activeSet.has(row.module_id)) {
      await supabaseAdmin.from("organisation_modules").update({
        status: "inactive",
        deactivated_at: new Date().toISOString(),
      }).eq("id", row.id);
    }
  }
}

function simulate(body: string): Response {
  const simulated: SimulatedEvent = {
    type: "simulated.invoice.paid",
    data: { body },
  };
  console.log("Simulated Stripe webhook", simulated);
  return json({ status: "ok", message: "simulated", data: simulated });
}

function json(payload: unknown, status = 200): Response {
  return new Response(JSON.stringify(payload), {
    status,
    headers: { "Content-Type": "application/json" },
  });
}


