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
      Deno.env.get("SUPABASE_SERVICE_ROLE_KEY") ?? ""
    );

    const authHeader = req.headers.get("Authorization");
    if (!authHeader) {
      return new Response(JSON.stringify({ error: "Unauthorized" }), {
        status: 401,
        headers: { ...corsHeaders, "Content-Type": "application/json" },
      });
    }

    const { data: { user } } = await supabaseClient.auth.getUser(authHeader.replace("Bearer ", ""));
    if (!user) {
      return new Response(JSON.stringify({ error: "Unauthorized" }), {
        status: 401,
        headers: { ...corsHeaders, "Content-Type": "application/json" },
      });
    }

    const body = await req.json();
    const targetUserId = body.userId || user.id;
    const reason = body.reason || "User requested data erasure";

    const { data: userRole } = await supabaseClient
      .from("user_roles")
      .select("org_id")
      .eq("user_id", user.id)
      .single();

    if (!userRole) {
      return new Response(JSON.stringify({ error: "Organization not found" }), {
        status: 404,
        headers: { ...corsHeaders, "Content-Type": "application/json" },
      });
    }

    const { data: existingRequest } = await supabaseClient
      .from("data_erasure_queue")
      .select("*")
      .eq("user_id", targetUserId)
      .eq("status", "pending")
      .maybeSingle();

    if (existingRequest) {
      return new Response(
        JSON.stringify({ message: "Erasure request already pending", request: existingRequest }),
        {
          status: 200,
          headers: { ...corsHeaders, "Content-Type": "application/json" },
        }
      );
    }

    const { data: queueEntry, error: queueError } = await supabaseClient
      .from("data_erasure_queue")
      .insert({
        user_id: targetUserId,
        tenant_id: userRole.org_id,
        status: "pending",
        reason,
        metadata: {
          requestor_id: user.id,
          request_ip: req.headers.get("x-forwarded-for"),
        },
      })
      .select()
      .single();

    if (queueError) throw queueError;

    await supabaseClient.from("audit_trail").insert({
      tenant_id: userRole.org_id,
      actor_id: user.id,
      action: "request_data_erasure",
      entity: "user",
      entity_id: targetUserId,
      metadata: {
        reason,
        queue_id: queueEntry.id,
      },
    });

    return new Response(
      JSON.stringify({
        success: true,
        message: "Data erasure request submitted",
        request: queueEntry,
      }),
      {
        status: 200,
        headers: { ...corsHeaders, "Content-Type": "application/json" },
      }
    );
  } catch (error) {
    console.error("Erase data error:", error);
    return new Response(JSON.stringify({ error: error.message }), {
      status: 500,
      headers: { ...corsHeaders, "Content-Type": "application/json" },
    });
  }
});
