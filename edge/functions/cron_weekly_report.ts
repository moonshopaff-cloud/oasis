import { serve } from "https://deno.land/std@0.224.0/http/server.ts";
import { CONFIG } from "./_shared/config.ts";
import { supabaseAdmin, upsertNotification } from "./_shared/supabase.ts";

serve(async (req) => {
  await req.json().catch(() => ({}));

  if (!supabaseAdmin) {
    console.log("Simulated cron_weekly_report run");
    return json({ status: "ok", message: "simulated", data: { processed: 0 } });
  }

  const since = new Date();
  since.setDate(since.getDate() - 7);
  const sinceIso = since.toISOString();
  const now = new Date();

  const { data: organisations, error } = await supabaseAdmin
    .from("organisations")
    .select("id, name, currency");

  if (error) {
    console.error("Failed to fetch organisations", error);
    return json({ status: "error", message: "database-error", data: { error: String(error) } }, 500);
  }

  let processed = 0;

  for (const org of organisations ?? []) {
    const summary = await buildWeeklySummary(org.id, sinceIso, now.toISOString());
    const ownerEmail = await findOwnerEmail(org.id);
    if (!ownerEmail) continue;

    await upsertNotification({
      orgId: org.id,
      template: "weekly_report",
      recipient: ownerEmail,
      payload: {
        organisation: org.name,
        currency: org.currency ?? CONFIG.brandName,
        generated_at: now.toISOString(),
        ...summary,
      },
    });
    processed += 1;
  }

  return json({ status: "ok", message: "processed", data: { processed } });
});

async function buildWeeklySummary(orgId: string, sinceIso: string, nowIso: string) {
  const { count: newClientsCount, error: clientsError } = await supabaseAdmin!
    .from("clients")
    .select("id", { count: "exact", head: true })
    .eq("org_id", orgId)
    .gte("created_at", sinceIso);

  if (clientsError) throw clientsError;

  const { data: invoices, error: invoicesError } = await supabaseAdmin!
    .from("documents")
    .select("total_ttc, status, due_at")
    .eq("org_id", orgId)
    .eq("doc_type", "invoice")
    .gte("created_at", sinceIso);

  if (invoicesError) throw invoicesError;

  const totalIssued = invoices?.length ?? 0;
  const totalPaid = invoices?.reduce((acc, invoice) => {
    return acc + (invoice.status === "paid" ? Number(invoice.total_ttc ?? 0) : 0);
  }, 0) ?? 0;

  const overdueCount = invoices?.filter((invoice) =>
    invoice.status !== "paid" && invoice.due_at && new Date(invoice.due_at) < new Date(nowIso)
  ).length ?? 0;

  const { data: quotes, error: quotesError } = await supabaseAdmin!
    .from("documents")
    .select("id")
    .eq("org_id", orgId)
    .eq("doc_type", "quote")
    .gte("created_at", sinceIso);

  if (quotesError) throw quotesError;

  return {
    new_clients: newClientsCount ?? 0,
    invoices_issued: totalIssued,
    invoices_paid_amount: totalPaid,
    invoices_overdue: overdueCount,
    quotes_created: quotes?.length ?? 0,
  };
}

async function findOwnerEmail(orgId: string) {
  const { data: owner, error } = await supabaseAdmin!
    .from("org_members")
    .select("user_id")
    .eq("org_id", orgId)
    .eq("role", "owner")
    .eq("status", "active")
    .maybeSingle();

  if (error || !owner) {
    return null;
  }

  const { data: user, error: userError } = await supabaseAdmin!.auth.admin.getUserById(owner.user_id);
  if (userError || !user?.user?.email) {
    return null;
  }

  return user.user.email;
}

function json(payload: unknown, status = 200): Response {
  return new Response(JSON.stringify(payload), {
    status,
    headers: { "Content-Type": "application/json" },
  });
}
