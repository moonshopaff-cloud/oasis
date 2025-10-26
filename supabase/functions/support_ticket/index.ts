import { serve } from "https://deno.land/std@0.224.0/http/server.ts";

serve(async (req) => {
  try {
    const body = await req.json();
    const { type, message, email } = body ?? {};

    if (!type || !message) {
      return new Response(
        JSON.stringify({ error: "type and message required" }),
        { status: 400, headers: { "content-type": "application/json" } },
      );
    }

    // deno-lint-ignore no-explicit-any
    const client = (req as any).supabaseClient;
    const { data: userData } = await client.auth.getUser();
    const userId = userData?.user?.id ?? null;

    let orgId: string | null = null;
    if (userId) {
      const { data: membership } = await client
        .from("org_members")
        .select("org_id")
        .eq("user_id", userId)
        .eq("status", "active")
        .limit(1)
        .maybeSingle();
      orgId = membership?.org_id ?? null;
    }

    const { data, error } = await client
      .from("support_tickets")
      .insert({
        org_id: orgId,
        user_id: userId,
        email,
        kind: type,
        message,
      })
      .select("*")
      .single();

    if (error) {
      throw error;
    }

    return new Response(
      JSON.stringify({ ok: true, ticket: data }),
      { headers: { "content-type": "application/json" } },
    );
  } catch (error) {
    return new Response(
      JSON.stringify({ error: String(error) }),
      { status: 500, headers: { "content-type": "application/json" } },
    );
  }
});
