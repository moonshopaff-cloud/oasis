import { serve } from "https://deno.land/std@0.168.0/http/server.ts";
import { createClient } from "https://esm.sh/@supabase/supabase-js@2";

const corsHeaders = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers":
    "authorization, x-client-info, apikey, content-type",
};

interface RefreshRequest {
  view?: "all" | "sales" | "clients" | "products" | "ia_usage";
  orgId?: string;
}

serve(async (req) => {
  if (req.method === "OPTIONS") {
    return new Response(null, { headers: corsHeaders });
  }

  try {
    const supabaseClient = createClient(
      Deno.env.get("SUPABASE_URL") ?? "",
      Deno.env.get("SUPABASE_SERVICE_ROLE_KEY") ?? "",
    );

    // For CRON jobs, check for authorization header
    // For manual calls, verify user authentication
    const authHeader = req.headers.get("Authorization");
    let isAuthorized = false;

    if (authHeader) {
      const {
        data: { user },
      } = await supabaseClient.auth.getUser(authHeader.replace("Bearer ", ""));

      if (user) {
        // Check if user has admin role
        const { data: userRole } = await supabaseClient
          .from("user_roles")
          .select("role")
          .eq("user_id", user.id)
          .single();

        isAuthorized = userRole?.role === "admin" || userRole?.role === "owner";
      }
    } else {
      // Check if this is a CRON job (verify secret token)
      const cronSecret = req.headers.get("X-Cron-Secret");
      isAuthorized = cronSecret === Deno.env.get("CRON_SECRET");
    }

    if (!isAuthorized) {
      return new Response(JSON.stringify({ error: "Unauthorized" }), {
        status: 401,
        headers: { ...corsHeaders, "Content-Type": "application/json" },
      });
    }

    const body: RefreshRequest = req.method === "POST" ? await req.json() : {};
    const { view = "all", orgId } = body;

    const results: Record<string, any> = {};
    const startTime = Date.now();

    // Views are automatically updated by PostgreSQL, but we can trigger
    // manual refresh for materialized views if they exist
    // For now, we'll just verify the views are accessible and log stats

    const views = ["v_sales_by_month", "v_clients_activity", "v_products_top", "v_ia_usage_summary"];
    const viewsToRefresh = view === "all"
      ? views
      : views.filter(v => v.includes(view));

    for (const viewName of viewsToRefresh) {
      try {
        let query = supabaseClient.from(viewName).select("*", { count: "exact", head: true });

        if (orgId) {
          query = query.eq("org_id", orgId);
        }

        const { count, error } = await query;

        if (error) {
          results[viewName] = { status: "error", error: error.message };
        } else {
          results[viewName] = { status: "ok", records: count };
        }
      } catch (error) {
        results[viewName] = { status: "error", error: error.message };
      }
    }

    const duration = Date.now() - startTime;

    // Log the refresh operation
    await supabaseClient.from("reports").insert({
      org_id: orgId || "system",
      type: "refresh_log",
      data: {
        view,
        results,
        duration_ms: duration,
        timestamp: new Date().toISOString(),
      },
    });

    return new Response(
      JSON.stringify({
        success: true,
        duration_ms: duration,
        results,
        timestamp: new Date().toISOString(),
      }),
      {
        status: 200,
        headers: { ...corsHeaders, "Content-Type": "application/json" },
      }
    );
  } catch (error) {
    console.error("Refresh error:", error);
    return new Response(
      JSON.stringify({ error: error.message }),
      {
        status: 500,
        headers: { ...corsHeaders, "Content-Type": "application/json" },
      }
    );
  }
});
