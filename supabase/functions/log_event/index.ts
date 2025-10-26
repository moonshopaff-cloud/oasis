import { serve } from "https://deno.land/std@0.224.0/http/server.ts";
import { createClient } from "https://cdn.jsdelivr.net/npm/@supabase/supabase-js@2.46.0/+esm";

interface LogEventPayload {
  level: "debug" | "info" | "warning" | "error" | "critical";
  message: string;
  orgId?: string;
  userId?: string;
  error?: string;
  stackTrace?: string;
  context?: Record<string, unknown>;
  platform?: string;
  environment?: string;
}

// Environment configuration
const SUPABASE_URL = Deno.env.get("SUPABASE_URL") || "http://127.0.0.1:8000";
const SERVICE_ROLE_KEY = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY") ||
  "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZS1kZW1vIiwicm9sZSI6InNlcnZpY2Vfcm9sZSIsImV4cCI6MTk4MzgxMjk5Nn0.EGIM96RAZx35lJzdJsyH-qQwv8Hdp7fsn3W0YpN81IU";

const supabaseAdmin = createClient(SUPABASE_URL, SERVICE_ROLE_KEY, {
  auth: { persistSession: false },
});

serve(async (req) => {
  // CORS headers for browser requests
  if (req.method === "OPTIONS") {
    return new Response(null, {
      headers: {
        "Access-Control-Allow-Origin": "*",
        "Access-Control-Allow-Methods": "POST, OPTIONS",
        "Access-Control-Allow-Headers": "Content-Type, Authorization",
      },
    });
  }

  if (req.method !== "POST") {
    return json({ status: "error", message: "Method Not Allowed" }, 405);
  }

  try {
    const body = (await req.json().catch(() => null)) as LogEventPayload | null;

    if (!body || !body.level || !body.message) {
      return json(
        { status: "error", message: "Missing required fields: level and message" },
        400
      );
    }

    // Validate log level
    const validLevels = ["debug", "info", "warning", "error", "critical"];
    if (!validLevels.includes(body.level)) {
      return json(
        { status: "error", message: `Invalid level. Must be one of: ${validLevels.join(", ")}` },
        400
      );
    }

    console.log(`[log_event] Logging ${body.level}: ${body.message}`);

    // Insert log into app_logs table
    const { data, error } = await supabaseAdmin
      .from("app_logs")
      .insert({
        level: body.level,
        message: body.message,
        org_id: body.orgId || null,
        user_id: body.userId || null,
        error: body.error || null,
        stack_trace: body.stackTrace || null,
        context: body.context || {},
        platform: body.platform || "unknown",
        environment: body.environment || "production",
      })
      .select()
      .single();

    if (error) {
      console.error("[log_event] Database error:", error);
      return json(
        { status: "error", message: "Failed to insert log", data: { error: String(error) } },
        500
      );
    }

    console.log(`[log_event] Log inserted successfully with id: ${data.id}`);

    return json(
      {
        status: "ok",
        message: "Log event recorded",
        data: { logId: data.id },
      },
      201
    );
  } catch (error) {
    console.error("[log_event] Exception:", error);
    return json(
      { status: "error", message: "Internal server error", data: { error: String(error) } },
      500
    );
  }
});

function json(payload: unknown, status = 200): Response {
  return new Response(JSON.stringify(payload), {
    status,
    headers: {
      "Content-Type": "application/json",
      "Access-Control-Allow-Origin": "*",
    },
  });
}
