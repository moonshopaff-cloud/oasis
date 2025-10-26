import { serve } from "https://deno.land/std@0.224.0/http/server.ts";
import { SMTPClient } from "smtp";
import { CONFIG } from "./_shared/config.ts";
import { supabaseAdmin } from "./_shared/supabase.ts";

interface EmailPayload {
  recipient: string;
  subject: string;
  html?: string;
  text?: string;
  template?: string;
  notificationId?: string;
  orgId?: string;
  payload?: Record<string, unknown>;
  from?: string;
}

serve(async (req) => {
  if (req.method !== "POST") {
    return json({ status: "error", message: "Method Not Allowed" }, 405);
  }

  const payload = (await req.json().catch(() => null)) as EmailPayload | null;
  if (!payload?.recipient || !payload.subject || (!payload.html && !payload.text)) {
    return json({ status: "error", message: "Missing email parameters" }, 400);
  }

  if (CONFIG.simulation) {
    console.log("Simulated email", payload);
    await markNotification(payload, "sent");
    return json({ status: "ok", message: "simulated", data: { recipient: payload.recipient } });
  }

  try {
    const client = new SMTPClient({
      connection: {
        hostname: CONFIG.smtpHost,
        port: CONFIG.smtpPort,
        tls: CONFIG.smtpPort === 465,
        auth: {
          username: CONFIG.smtpUser,
          password: CONFIG.smtpPass,
        },
      },
    });

    await client.send({
      from: payload.from ?? `${CONFIG.brandName} <${CONFIG.smtpUser}>`,
      to: payload.recipient,
      subject: payload.subject,
      content: payload.text ?? "",
      html: payload.html,
    });
    await client.close();

    await markNotification(payload, "sent");
    return json({ status: "ok", message: "sent" });
  } catch (error) {
    console.error("SMTP send failed", error);
    await markNotification(payload, "failed", String(error));
    return json({ status: "error", message: "smtp-failed", data: { error: String(error) } }, 500);
  }
});

async function markNotification(payload: EmailPayload, status: "sent" | "failed", error?: string) {
  if (!payload.notificationId || !supabaseAdmin) {
    console.log("Notification status (simulated)", { payload, status, error });
    return;
  }

  const update = {
    status,
    updated_at: new Date().toISOString(),
    payload: status === "failed"
      ? { ...(payload.payload ?? {}), error }
      : payload.payload ?? {},
  };

  await supabaseAdmin.from("notifications_log").update(update).eq("id", payload.notificationId);
}

function json(payload: unknown, status = 200): Response {
  return new Response(JSON.stringify(payload), {
    status,
    headers: { "Content-Type": "application/json" },
  });
}
