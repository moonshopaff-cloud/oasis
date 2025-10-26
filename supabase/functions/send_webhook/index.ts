import { serve } from "https://deno.land/std@0.224.0/http/server.ts";
import { createClient } from "https://cdn.jsdelivr.net/npm/@supabase/supabase-js@2.46.0/+esm";
import { createHmac } from "https://deno.land/std@0.224.0/crypto/mod.ts";

interface WebhookPayload {
  event: string;
  orgId: string;
  data: Record<string, any>;
  timestamp?: string;
}

// Environment configuration
const SUPABASE_URL = Deno.env.get("SUPABASE_URL") || "http://127.0.0.1:8000";
const SERVICE_ROLE_KEY = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY") ||
  "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZS1kZW1vIiwicm9sZSI6InNlcnZpY2Vfcm9sZSIsImV4cCI6MTk4MzgxMjk5Nn0.EGIM96RAZx35lJzdJsyH-qQwv8Hdp7fsn3W0YpN81IU";

const supabaseAdmin = createClient(SUPABASE_URL, SERVICE_ROLE_KEY, {
  auth: { persistSession: false },
});

serve(async (req) => {
  if (req.method !== "POST") {
    return jsonResponse({ error: "Method not allowed" }, 405);
  }

  try {
    const payload: WebhookPayload = await req.json();

    if (!payload.event || !payload.orgId || !payload.data) {
      return jsonResponse({
        error: "Missing required fields: event, orgId, data",
      }, 400);
    }

    console.log(`[Webhook] Triggering event: ${payload.event} for org: ${payload.orgId}`);

    // Find all active webhook subscriptions for this event and org
    const { data: subscriptions, error } = await supabaseAdmin
      .from("webhook_subscriptions")
      .select("*")
      .eq("org_id", payload.orgId)
      .eq("event", payload.event)
      .eq("is_active", true);

    if (error) {
      console.error("[Webhook] Error fetching subscriptions:", error);
      return jsonResponse({
        error: "Failed to fetch webhook subscriptions",
        message: error.message,
      }, 500);
    }

    if (!subscriptions || subscriptions.length === 0) {
      console.log("[Webhook] No active subscriptions found");
      return jsonResponse({
        message: "No active subscriptions for this event",
        triggered: 0,
      });
    }

    console.log(`[Webhook] Found ${subscriptions.length} subscription(s)`);

    // Send webhooks in parallel
    const results = await Promise.allSettled(
      subscriptions.map((sub) => sendWebhook(sub, payload))
    );

    const successful = results.filter((r) => r.status === "fulfilled").length;
    const failed = results.filter((r) => r.status === "rejected").length;

    return jsonResponse({
      message: "Webhooks triggered",
      triggered: subscriptions.length,
      successful,
      failed,
    });
  } catch (error) {
    console.error("[Webhook] Error:", error);
    return jsonResponse({
      error: "Internal server error",
      message: String(error),
    }, 500);
  }
});

async function sendWebhook(
  subscription: any,
  payload: WebhookPayload,
  attemptNumber = 1
): Promise<void> {
  const maxRetries = subscription.max_retries || 3;
  const retryDelay = subscription.retry_delay_seconds || 60;

  try {
    // Prepare webhook payload
    const webhookPayload = {
      event: payload.event,
      data: payload.data,
      timestamp: payload.timestamp || new Date().toISOString(),
      subscription_id: subscription.id,
    };

    const payloadString = JSON.stringify(webhookPayload);

    // Generate HMAC signature
    const signature = await generateHmacSignature(payloadString, subscription.secret);

    // Prepare headers
    const headers: Record<string, string> = {
      "Content-Type": "application/json",
      "X-Webhook-Signature": signature,
      "X-Webhook-Event": payload.event,
      "X-Webhook-ID": subscription.id,
      "X-Webhook-Timestamp": webhookPayload.timestamp,
      "User-Agent": "Oasis-Webhook/1.0",
    };

    // Add custom headers from subscription
    if (subscription.headers) {
      Object.assign(headers, subscription.headers);
    }

    console.log(`[Webhook] Sending to ${subscription.target_url} (attempt ${attemptNumber}/${maxRetries})`);

    // Send webhook
    const response = await fetch(subscription.target_url, {
      method: "POST",
      headers,
      body: payloadString,
    });

    const statusCode = response.status;
    const responseBody = await response.text().catch(() => "");

    console.log(`[Webhook] Response: ${statusCode}`);

    // Log delivery attempt
    await supabaseAdmin.from("webhook_deliveries").insert({
      webhook_id: subscription.id,
      event: payload.event,
      payload: webhookPayload,
      target_url: subscription.target_url,
      status_code: statusCode,
      response_body: responseBody.substring(0, 1000), // Limit to 1KB
      attempt_number: attemptNumber,
    });

    // Check if successful (2xx status code)
    if (statusCode >= 200 && statusCode < 300) {
      console.log(`[Webhook] Successfully delivered`);
      return;
    }

    // If not successful and we have retries left, schedule retry
    if (attemptNumber < maxRetries) {
      console.log(`[Webhook] Failed with status ${statusCode}, will retry in ${retryDelay}s`);

      // Schedule retry (simplified: just delay and retry in same function call)
      await new Promise((resolve) => setTimeout(resolve, retryDelay * 1000));
      return await sendWebhook(subscription, payload, attemptNumber + 1);
    }

    throw new Error(`Webhook failed after ${maxRetries} attempts with status ${statusCode}`);
  } catch (error) {
    console.error(`[Webhook] Error on attempt ${attemptNumber}:`, error);

    // Log failed delivery
    await supabaseAdmin.from("webhook_deliveries").insert({
      webhook_id: subscription.id,
      event: payload.event,
      payload: {
        event: payload.event,
        data: payload.data,
        timestamp: payload.timestamp || new Date().toISOString(),
      },
      target_url: subscription.target_url,
      error: String(error),
      attempt_number: attemptNumber,
    });

    // Retry if we have attempts left
    if (attemptNumber < maxRetries) {
      console.log(`[Webhook] Retrying in ${retryDelay}s...`);
      await new Promise((resolve) => setTimeout(resolve, retryDelay * 1000));
      return await sendWebhook(subscription, payload, attemptNumber + 1);
    }

    throw error;
  }
}

async function generateHmacSignature(payload: string, secret: string): Promise<string> {
  const encoder = new TextEncoder();
  const keyData = encoder.encode(secret);
  const messageData = encoder.encode(payload);

  const key = await crypto.subtle.importKey(
    "raw",
    keyData,
    { name: "HMAC", hash: "SHA-256" },
    false,
    ["sign"]
  );

  const signature = await crypto.subtle.sign("HMAC", key, messageData);
  const signatureArray = Array.from(new Uint8Array(signature));
  return signatureArray.map((b) => b.toString(16).padStart(2, "0")).join("");
}

function jsonResponse(data: any, status = 200): Response {
  return new Response(JSON.stringify(data), {
    status,
    headers: {
      "Content-Type": "application/json",
      "Access-Control-Allow-Origin": "*",
    },
  });
}
