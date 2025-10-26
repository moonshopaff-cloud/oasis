import { SupabaseClient } from "https://cdn.jsdelivr.net/npm/@supabase/supabase-js@2.46.0/+esm";
import { AuthContext } from "../auth.ts";

export async function handleInvoicesRoute(
  method: string,
  url: URL,
  body: any,
  auth: AuthContext,
  supabase: SupabaseClient
): Promise<Response> {
  const pathParts = url.pathname.split("/").filter(Boolean);
  const invoiceId = pathParts[pathParts.length - 1];
  const isDetailRoute = invoiceId && invoiceId !== "invoices";

  try {
    switch (method) {
      case "GET":
        return isDetailRoute
          ? await getInvoice(invoiceId, auth, supabase)
          : await listInvoices(url, auth, supabase);

      case "POST":
        if (isDetailRoute) {
          return jsonResponse({ error: "Method not allowed" }, 405);
        }
        return await createInvoice(body, auth, supabase);

      case "PATCH":
      case "PUT":
        if (!isDetailRoute) {
          return jsonResponse({ error: "Invoice ID required" }, 400);
        }
        return await updateInvoice(invoiceId, body, auth, supabase);

      case "DELETE":
        if (!isDetailRoute) {
          return jsonResponse({ error: "Invoice ID required" }, 400);
        }
        return await deleteInvoice(invoiceId, auth, supabase);

      default:
        return jsonResponse({ error: "Method not allowed" }, 405);
    }
  } catch (error) {
    console.error("[Invoices] Error:", error);
    return jsonResponse(
      { error: "Internal server error", message: String(error) },
      500
    );
  }
}

async function listInvoices(
  url: URL,
  auth: AuthContext,
  supabase: SupabaseClient
): Promise<Response> {
  const limit = parseInt(url.searchParams.get("limit") || "50");
  const offset = parseInt(url.searchParams.get("offset") || "0");
  const status = url.searchParams.get("status");

  let query = supabase
    .from("invoices")
    .select("*")
    .eq("org_id", auth.orgId)
    .order("created_at", { ascending: false })
    .range(offset, offset + limit - 1);

  if (status) {
    query = query.eq("status", status);
  }

  const { data, error } = await query;

  if (error) {
    return jsonResponse({ error: "Failed to fetch invoices", message: error.message }, 500);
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

async function getInvoice(
  invoiceId: string,
  auth: AuthContext,
  supabase: SupabaseClient
): Promise<Response> {
  const { data, error } = await supabase
    .from("invoices")
    .select("*")
    .eq("id", invoiceId)
    .eq("org_id", auth.orgId)
    .maybeSingle();

  if (error) {
    return jsonResponse({ error: "Failed to fetch invoice", message: error.message }, 500);
  }

  if (!data) {
    return jsonResponse({ error: "Invoice not found" }, 404);
  }

  return jsonResponse({ data });
}

async function createInvoice(
  body: any,
  auth: AuthContext,
  supabase: SupabaseClient
): Promise<Response> {
  if (!body || !body.client_id) {
    return jsonResponse({ error: "Missing required field: client_id" }, 400);
  }

  const invoiceData = {
    org_id: auth.orgId,
    client_id: body.client_id,
    number: body.number || `INV-${Date.now()}`,
    date: body.date || new Date().toISOString(),
    due_date: body.due_date || null,
    status: body.status || "draft",
    subtotal: body.subtotal || 0,
    tax: body.tax || 0,
    total: body.total || 0,
    notes: body.notes || null,
    items: body.items || [],
    metadata: body.metadata || {},
  };

  const { data, error } = await supabase
    .from("invoices")
    .insert(invoiceData)
    .select()
    .single();

  if (error) {
    return jsonResponse({ error: "Failed to create invoice", message: error.message }, 500);
  }

  return jsonResponse({ data }, 201);
}

async function updateInvoice(
  invoiceId: string,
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
    .from("invoices")
    .update(updateData)
    .eq("id", invoiceId)
    .eq("org_id", auth.orgId)
    .select()
    .maybeSingle();

  if (error) {
    return jsonResponse({ error: "Failed to update invoice", message: error.message }, 500);
  }

  if (!data) {
    return jsonResponse({ error: "Invoice not found" }, 404);
  }

  return jsonResponse({ data });
}

async function deleteInvoice(
  invoiceId: string,
  auth: AuthContext,
  supabase: SupabaseClient
): Promise<Response> {
  const { error } = await supabase
    .from("invoices")
    .delete()
    .eq("id", invoiceId)
    .eq("org_id", auth.orgId);

  if (error) {
    return jsonResponse({ error: "Failed to delete invoice", message: error.message }, 500);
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
