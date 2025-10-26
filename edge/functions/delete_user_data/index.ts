import { serve } from "https://deno.land/std@0.224.0/http/server.ts";

serve(async (req) => {
  try {
    // deno-lint-ignore no-explicit-any
    const client = (req as any).supabaseClient;
    const { data: userData, error: userErr } = await client.auth.getUser();
    if (userErr || !userData?.user) {
      return new Response(JSON.stringify({ error: "unauthorized" }), {
        status: 401,
        headers: { "content-type": "application/json" },
      });
    }

    const userId = userData.user.id;
    await client.from("user_consents").delete().eq("user_id", userId);
    await client.from("audit_log").delete().eq("user_id", userId);

    return new Response(JSON.stringify({ ok: true, user_id: userId }), {
      headers: { "content-type": "application/json" },
    });
  } catch (error) {
    return new Response(JSON.stringify({ error: String(error) }), {
      status: 500,
      headers: { "content-type": "application/json" },
    });
  }
});
