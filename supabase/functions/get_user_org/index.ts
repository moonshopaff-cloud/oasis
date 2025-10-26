import { serve } from "https://deno.land/std@0.224.0/http/server.ts";
import { createClient } from "https://cdn.jsdelivr.net/npm/@supabase/supabase-js@2.46.0/+esm";

interface GetUserOrgPayload {
  userId?: string;
}

// Hard-coded local development keys (safe for local use only)
const LOCAL_SUPABASE_URL = Deno.env.get("SUPABASE_URL") || "http://127.0.0.1:8000";
const LOCAL_SERVICE_ROLE_KEY = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY") ||
  "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZS1kZW1vIiwicm9sZSI6InNlcnZpY2Vfcm9sZSIsImV4cCI6MTk4MzgxMjk5Nn0.EGIM96RAZx35lJzdJsyH-qQwv8Hdp7fsn3W0YpN81IU";

const supabaseAdmin = createClient(LOCAL_SUPABASE_URL, LOCAL_SERVICE_ROLE_KEY, {
  auth: { persistSession: false },
});

serve(async (req) => {
  if (req.method !== "POST") {
    return json({ status: "error", message: "Method Not Allowed" }, 405);
  }

  const body = (await req.json().catch(() => null)) as GetUserOrgPayload | null;
  const userId = body?.userId;

  if (!userId) {
    return json({ status: "error", message: "userId required" }, 400);
  }

  console.log(`[get_user_org] Fetching org for userId: ${userId}`);

  try {
    // Utiliser service_role pour contourner RLS
    console.log(`[get_user_org] Querying org_members table...`);
    const { data, error } = await supabaseAdmin
      .from("org_members")
      .select("org_id, role, status")
      .eq("user_id", userId)
      .eq("status", "active")
      .maybeSingle();

    if (error) {
      console.error("[get_user_org] Database error:", error);
      return json(
        { status: "error", message: "database_error", data: { error: String(error) } },
        500
      );
    }

    if (!data) {
      console.log(`[get_user_org] No org membership found for user ${userId}`);
      return json({
        status: "ok",
        data: { orgId: null, role: null, message: "no_org_membership" },
      });
    }

    console.log(`[get_user_org] Found org_id=${data.org_id}, role=${data.role}`);
    return json({
      status: "ok",
      data: {
        orgId: data.org_id,
        role: data.role,
      },
    }, 200, true); // Enable caching for successful responses
  } catch (error) {
    console.error("[get_user_org] Exception:", error);
    return json(
      { status: "error", message: "exception", data: { error: String(error) } },
      500
    );
  }
});

function json(payload: unknown, status = 200, cacheable = false): Response {
  const headers: Record<string, string> = {
    "Content-Type": "application/json",
    "Access-Control-Allow-Origin": "*",
  };

  // Add cache headers for successful cacheable responses
  if (status === 200 && cacheable) {
    headers["Cache-Control"] = "public, max-age=600, s-maxage=600"; // 10 minutes
    headers["CDN-Cache-Control"] = "max-age=600";
    headers["Vercel-CDN-Cache-Control"] = "max-age=600";
  } else {
    // Don't cache errors or non-cacheable responses
    headers["Cache-Control"] = "no-store, no-cache, must-revalidate";
  }

  return new Response(JSON.stringify(payload), {
    status,
    headers,
  });
}
