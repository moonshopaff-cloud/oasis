import { serve } from "https://deno.land/std@0.224.0/http/server.ts";
import { CONFIG } from "./_shared/config.ts";
import { supabaseAdmin, upsertNotification } from "./_shared/supabase.ts";

const STAGES = [
  { days: 30, template: "invoice_overdue_d30" },
  { days: 14, template: "invoice_overdue_d14" },
  { days: 7, template: "invoice_overdue_d7" },
];

serve(async (req) => {
  await req.json().catch(() => ({})); // drain body if provided

  if (!supabaseAdmin) {
    console.log("Simulated cron_overdue_invoices run");
    return json({ status: "ok", message: "simulated", data: { processed: 0 } });
  }

  const now = new Date();
  const { data: invoices, error } = await supabaseAdmin
    .from("documents")
    .select(`
      id,
      org_id,
      number,
      due_at,
      status,
      meta,
      client:clients!documents_client_id_fkey (
        email,
        company,
        first_name,
        last_name
      )
    `)
    .eq("doc_type", "invoice")
    .neq("status", "paid")
    .lt("due_at", now.toISOString());

  if (error) {
    console.error("Failed to fetch overdue invoices", error);
    return json({ status: "error", message: "database-error", data: { error: String(error) } }, 500);
  }

  let processed = 0;

  for (const invoice of invoices ?? []) {
    if (!invoice.due_at) continue;

    const daysOverdue = Math.floor((now.getTime() - new Date(invoice.due_at).getTime()) / (1000 * 60 * 60 * 24));
    const lastStage = invoice.meta?.last_overdue_stage ?? 0;
    const stage = STAGES.find((s) => daysOverdue >= s.days && s.days > lastStage);
    if (!stage) continue;

    const recipient = invoice.client?.email;
    if (!recipient) continue;

    await upsertNotification({
      orgId: invoice.org_id,
      template: stage.template,
      recipient,
      payload: {
        document_id: invoice.id,
        document_number: invoice.number,
        days_overdue: daysOverdue,
        client_name: invoice.client?.company
          ?? `${invoice.client?.first_name ?? ""} ${invoice.client?.last_name ?? ""}`.trim(),
      },
    });

    const newStatus = stage.days >= 14 && invoice.status !== "overdue" ? "overdue" : invoice.status;
    const { error: updateError } = await supabaseAdmin
      .from("documents")
      .update({
        status: newStatus,
        meta: {
          ...(invoice.meta ?? {}),
          last_overdue_stage: stage.days,
          last_overdue_notified_at: now.toISOString(),
        },
        updated_at: now.toISOString(),
      })
      .eq("id", invoice.id);

    if (updateError) {
      console.error("Failed to update invoice overdue metadata", updateError);
      continue;
    }

    processed += 1;
  }

  return json({ status: "ok", message: "processed", data: { processed } });
});

function json(payload: unknown, status = 200): Response {
  return new Response(JSON.stringify(payload), {
    status,
    headers: { "Content-Type": "application/json" },
  });
}

