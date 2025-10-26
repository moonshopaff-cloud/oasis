import { createClient, SupabaseClient } from "https://cdn.jsdelivr.net/npm/@supabase/supabase-js@2.46.0/+esm";
import { CONFIG } from "./config.ts";

let client: SupabaseClient | null = null;

if (!CONFIG.simulation && CONFIG.supabaseServiceRoleKey) {
  client = createClient(CONFIG.supabaseUrl, CONFIG.supabaseServiceRoleKey, {
    auth: { persistSession: false },
  });
}

export const supabaseAdmin = client;

export async function upsertNotification(params: {
  orgId: string;
  template: string;
  recipient: string;
  payload: Record<string, unknown>;
  status?: "pending" | "sent" | "failed";
}) {
  if (!supabaseAdmin) {
    console.log("Simulated notification", params);
    return;
  }
  const { error } = await supabaseAdmin.from("notifications_log").insert({
    org_id: params.orgId,
    channel: "email",
    recipient: params.recipient,
    template: params.template,
    payload: params.payload,
    status: params.status ?? "pending",
  });
  if (error) throw error;
}
