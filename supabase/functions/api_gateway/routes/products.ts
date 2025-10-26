import { SupabaseClient } from "https://cdn.jsdelivr.net/npm/@supabase/supabase-js@2.46.0/+esm";
import { AuthContext } from "../auth.ts";

export async function handleProductsRoute(
  method: string,
  url: URL,
  body: any,
  auth: AuthContext,
  supabase: SupabaseClient
): Promise<Response> {
  const pathParts = url.pathname.split("/").filter(Boolean);
  const productId = pathParts[pathParts.length - 1];
  const isDetailRoute = productId && productId !== "products";

  try {
    switch (method) {
      case "GET":
        return isDetailRoute
          ? await getProduct(productId, auth, supabase)
          : await listProducts(url, auth, supabase);

      case "POST":
        if (isDetailRoute) {
          return jsonResponse({ error: "Method not allowed" }, 405);
        }
        return await createProduct(body, auth, supabase);

      case "PATCH":
      case "PUT":
        if (!isDetailRoute) {
          return jsonResponse({ error: "Product ID required" }, 400);
        }
        return await updateProduct(productId, body, auth, supabase);

      case "DELETE":
        if (!isDetailRoute) {
          return jsonResponse({ error: "Product ID required" }, 400);
        }
        return await deleteProduct(productId, auth, supabase);

      default:
        return jsonResponse({ error: "Method not allowed" }, 405);
    }
  } catch (error) {
    console.error("[Products] Error:", error);
    return jsonResponse(
      { error: "Internal server error", message: String(error) },
      500
    );
  }
}

async function listProducts(
  url: URL,
  auth: AuthContext,
  supabase: SupabaseClient
): Promise<Response> {
  const limit = parseInt(url.searchParams.get("limit") || "50");
  const offset = parseInt(url.searchParams.get("offset") || "0");
  const search = url.searchParams.get("search");

  let query = supabase
    .from("products")
    .select("*")
    .eq("org_id", auth.orgId)
    .order("created_at", { ascending: false })
    .range(offset, offset + limit - 1);

  if (search) {
    query = query.or(`name.ilike.%${search}%,sku.ilike.%${search}%`);
  }

  const { data, error } = await query;

  if (error) {
    return jsonResponse({ error: "Failed to fetch products", message: error.message }, 500);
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

async function getProduct(
  productId: string,
  auth: AuthContext,
  supabase: SupabaseClient
): Promise<Response> {
  const { data, error } = await supabase
    .from("products")
    .select("*")
    .eq("id", productId)
    .eq("org_id", auth.orgId)
    .maybeSingle();

  if (error) {
    return jsonResponse({ error: "Failed to fetch product", message: error.message }, 500);
  }

  if (!data) {
    return jsonResponse({ error: "Product not found" }, 404);
  }

  return jsonResponse({ data });
}

async function createProduct(
  body: any,
  auth: AuthContext,
  supabase: SupabaseClient
): Promise<Response> {
  if (!body || !body.name) {
    return jsonResponse({ error: "Missing required field: name" }, 400);
  }

  const productData = {
    org_id: auth.orgId,
    name: body.name,
    sku: body.sku || null,
    description: body.description || null,
    price: body.price || 0,
    cost: body.cost || 0,
    stock: body.stock || 0,
    unit: body.unit || "unit",
    category: body.category || null,
    metadata: body.metadata || {},
  };

  const { data, error } = await supabase
    .from("products")
    .insert(productData)
    .select()
    .single();

  if (error) {
    return jsonResponse({ error: "Failed to create product", message: error.message }, 500);
  }

  return jsonResponse({ data }, 201);
}

async function updateProduct(
  productId: string,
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
    .from("products")
    .update(updateData)
    .eq("id", productId)
    .eq("org_id", auth.orgId)
    .select()
    .maybeSingle();

  if (error) {
    return jsonResponse({ error: "Failed to update product", message: error.message }, 500);
  }

  if (!data) {
    return jsonResponse({ error: "Product not found" }, 404);
  }

  return jsonResponse({ data });
}

async function deleteProduct(
  productId: string,
  auth: AuthContext,
  supabase: SupabaseClient
): Promise<Response> {
  const { error } = await supabase
    .from("products")
    .delete()
    .eq("id", productId)
    .eq("org_id", auth.orgId);

  if (error) {
    return jsonResponse({ error: "Failed to delete product", message: error.message }, 500);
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
