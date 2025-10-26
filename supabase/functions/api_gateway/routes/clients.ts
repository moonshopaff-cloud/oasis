import { SupabaseClient } from "https://cdn.jsdelivr.net/npm/@supabase/supabase-js@2.46.0/+esm";
import { AuthContext } from "../auth.ts";

export async function handleClientsRoute(
  method: string,
  url: URL,
  body: any,
  auth: AuthContext,
  supabase: SupabaseClient
): Promise<Response> {
  const pathParts = url.pathname.split("/").filter(Boolean);
  const clientId = pathParts[pathParts.length - 1];
  const isDetailRoute = clientId && clientId !== "clients";

  try {
    switch (method) {
      case "GET":
        return isDetailRoute
          ? await getClient(clientId, auth, supabase)
          : await listClients(url, auth, supabase);

      case "POST":
        if (isDetailRoute) {
          return jsonResponse({ error: "Method not allowed" }, 405);
        }
        return await createClient(body, auth, supabase);

      case "PATCH":
      case "PUT":
        if (!isDetailRoute) {
          return jsonResponse({ error: "Client ID required" }, 400);
        }
        return await updateClient(clientId, body, auth, supabase);

      case "DELETE":
        if (!isDetailRoute) {
          return jsonResponse({ error: "Client ID required" }, 400);
        }
        return await deleteClient(clientId, auth, supabase);

      default:
        return jsonResponse({ error: "Method not allowed" }, 405);
    }
  } catch (error) {
    console.error("[Clients] Error:", error);
    return jsonResponse(
      { error: "Internal server error", message: String(error) },
      500
    );
  }
}

async function listClients(
  url: URL,
  auth: AuthContext,
  supabase: SupabaseClient
): Promise<Response> {
  const limit = parseInt(url.searchParams.get("limit") || "50");
  const offset = parseInt(url.searchParams.get("offset") || "0");
  const search = url.searchParams.get("search");

  let query = supabase
    .from("clients")
    .select("*")
    .eq("org_id", auth.orgId)
    .order("created_at", { ascending: false })
    .range(offset, offset + limit - 1);

  if (search) {
    query = query.or(`name.ilike.%${search}%,email.ilike.%${search}%`);
  }

  const { data, error } = await query;

  if (error) {
    return jsonResponse({ error: "Failed to fetch clients", message: error.message }, 500);
  }

  return jsonResponse({
    data,
    pagination: {
      limit,
      offset,
      total: data.length,
    },
  });
}

async function getClient(
  clientId: string,
  auth: AuthContext,
  supabase: SupabaseClient
): Promise<Response> {
  const { data, error } = await supabase
    .from("clients")
    .select("*")
    .eq("id", clientId)
    .eq("org_id", auth.orgId)
    .maybeSingle();

  if (error) {
    return jsonResponse({ error: "Failed to fetch client", message: error.message }, 500);
  }

  if (!data) {
    return jsonResponse({ error: "Client not found" }, 404);
  }

  return jsonResponse({ data });
}

async function createClient(
  body: any,
  auth: AuthContext,
  supabase: SupabaseClient
): Promise<Response> {
  if (!body || !body.name) {
    return jsonResponse({ error: "Missing required field: name" }, 400);
  }

  const clientData = {
    org_id: auth.orgId,
    name: body.name,
    email: body.email || null,
    phone: body.phone || null,
    address: body.address || null,
    notes: body.notes || null,
    metadata: body.metadata || {},
  };

  const { data, error } = await supabase
    .from("clients")
    .insert(clientData)
    .select()
    .single();

  if (error) {
    return jsonResponse({ error: "Failed to create client", message: error.message }, 500);
  }

  return jsonResponse({ data }, 201);
}

async function updateClient(
  clientId: string,
  body: any,
  auth: AuthContext,
  supabase: SupabaseClient
): Promise<Response> {
  if (!body || Object.keys(body).length === 0) {
    return jsonResponse({ error: "No fields to update" }, 400);
  }

  // Don't allow updating org_id
  const { org_id, id, ...updateData } = body;

  const { data, error } = await supabase
    .from("clients")
    .update(updateData)
    .eq("id", clientId)
    .eq("org_id", auth.orgId)
    .select()
    .maybeSingle();

  if (error) {
    return jsonResponse({ error: "Failed to update client", message: error.message }, 500);
  }

  if (!data) {
    return jsonResponse({ error: "Client not found" }, 404);
  }

  return jsonResponse({ data });
}

async function deleteClient(
  clientId: string,
  auth: AuthContext,
  supabase: SupabaseClient
): Promise<Response> {
  const { error } = await supabase
    .from("clients")
    .delete()
    .eq("id", clientId)
    .eq("org_id", auth.orgId);

  if (error) {
    return jsonResponse({ error: "Failed to delete client", message: error.message }, 500);
  }

  return jsonResponse({ success: true }, 200);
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
