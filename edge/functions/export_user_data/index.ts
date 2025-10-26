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

    const [consents, logs, modules] = await Promise.all([
      client.from("user_consents").select("*").eq("user_id", userId).limit(100),
      client
        .from("audit_log")
        .select("*")
        .eq("user_id", userId)
        .order("created_at", { ascending: false })
        .limit(500),
      client.from("modules_installed").select("*").limit(500),
    ]);

    const payload = {
      user_id: userId,
      exported_at: new Date().toISOString(),
      user_consents: consents?.data ?? [],
      audit_log: logs?.data ?? [],
      modules_installed: modules?.data ?? [],
    };

    return new Response(JSON.stringify(payload, null, 2), {
      headers: { "content-type": "application/json" },
    });
  } catch (error) {
    return new Response(JSON.stringify({ error: String(error) }), {
      status: 500,
      headers: { "content-type": "application/json" },
    });
  }
});
