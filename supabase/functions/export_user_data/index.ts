import { serve } from "https://deno.land/std@0.168.0/http/server.ts";
import { createClient } from "https://esm.sh/@supabase/supabase-js@2";

const corsHeaders = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers": "authorization, x-client-info, apikey, content-type",
};

serve(async (req) => {
  if (req.method === "OPTIONS") return new Response(null, { headers: corsHeaders });

  try {
    const supabaseClient = createClient(
      Deno.env.get("SUPABASE_URL") ?? "",
      Deno.env.get("SUPABASE_SERVICE_ROLE_KEY") ?? "",
      { global: { headers: { Authorization: req.headers.get("Authorization")! } } }
    );

    const { data: { user } } = await supabaseClient.auth.getUser();
    if (!user) {
      return new Response(JSON.stringify({ error: "Unauthorized" }), {
        status: 401,
        headers: { ...corsHeaders, "Content-Type": "application/json" },
      });
    }

    const body = req.method === "POST" ? await req.json() : {};
    const targetUserId = body.userId || user.id;

    const { data: targetUser } = await supabaseClient.auth.admin.getUserById(targetUserId);
    if (!targetUser) {
      return new Response(JSON.stringify({ error: "User not found" }), {
        status: 404,
        headers: { ...corsHeaders, "Content-Type": "application/json" },
      });
    }

    const exportData = {
      export_date: new Date().toISOString(),
      user: {
        id: targetUser.user.id,
        email: targetUser.user.email,
        created_at: targetUser.user.created_at,
      },
      data: {},
    };

    const { data: orgRoles } = await supabaseClient
      .from("user_roles")
      .select("*")
      .eq("user_id", targetUserId);

    exportData.data.organizations = orgRoles;

    const { data: consents } = await supabaseClient
      .from("consents")
      .select("*")
      .eq("user_id", targetUserId);
    exportData.data.consents = consents;

    return new Response(JSON.stringify(exportData, null, 2), {
      status: 200,
      headers: { ...corsHeaders, "Content-Type": "application/json" },
    });
  } catch (error) {
    return new Response(JSON.stringify({ error: error.message }), {
      status: 500,
      headers: { ...corsHeaders, "Content-Type": "application/json" },
    });
  }
});
