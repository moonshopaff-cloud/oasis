import { serve } from "https://deno.land/std@0.224.0/http/server.ts";
import { createClient } from "https://cdn.jsdelivr.net/npm/@supabase/supabase-js@2.46.0/+esm";
import { authenticate, requireAuth } from "./auth.ts";
import { handleClientsRoute } from "./routes/clients.ts";
import { handleProductsRoute } from "./routes/products.ts";
import { handleInvoicesRoute } from "./routes/invoices.ts";

// Environment configuration
const SUPABASE_URL = Deno.env.get("SUPABASE_URL") || "http://127.0.0.1:8000";
const SERVICE_ROLE_KEY = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY") ||
  "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZS1kZW1vIiwicm9sZSI6InNlcnZpY2Vfcm9sZSIsImV4cCI6MTk4MzgxMjk5Nn0.EGIM96RAZx35lJzdJsyH-qQwv8Hdp7fsn3W0YpN81IU";

const supabase = createClient(SUPABASE_URL, SERVICE_ROLE_KEY, {
  auth: { persistSession: false },
});

serve(async (req) => {
  const url = new URL(req.url);

  // CORS preflight
  if (req.method === "OPTIONS") {
    return new Response(null, {
      headers: {
        "Access-Control-Allow-Origin": "*",
        "Access-Control-Allow-Methods": "GET, POST, PUT, PATCH, DELETE, OPTIONS",
        "Access-Control-Allow-Headers": "Content-Type, Authorization",
        "Access-Control-Max-Age": "86400",
      },
    });
  }

  try {
    // Authenticate request
    const auth = await authenticate(req, supabase);
    const authCheck = requireAuth(auth);

    if (authCheck.error) {
      return authCheck.error;
    }

    // Parse request body if present
    let body = null;
    if (["POST", "PUT", "PATCH"].includes(req.method)) {
      try {
        body = await req.json();
      } catch {
        return jsonResponse({ error: "Invalid JSON body" }, 400);
      }
    }

    // Route requests
    if (url.pathname.startsWith("/api/v1/clients")) {
      // Check write scope for non-GET methods
      if (req.method !== "GET") {
        const scopeCheck = requireAuth(auth, "write");
        if (scopeCheck.error) return scopeCheck.error;
      }
      return await handleClientsRoute(req.method, url, body, auth!, supabase);
    }

    if (url.pathname.startsWith("/api/v1/products")) {
      // Check write scope for non-GET methods
      if (req.method !== "GET") {
        const scopeCheck = requireAuth(auth, "write");
        if (scopeCheck.error) return scopeCheck.error;
      }
      return await handleProductsRoute(req.method, url, body, auth!, supabase);
    }

    if (url.pathname.startsWith("/api/v1/invoices")) {
      // Check write scope for non-GET methods
      if (req.method !== "GET") {
        const scopeCheck = requireAuth(auth, "write");
        if (scopeCheck.error) return scopeCheck.error;
      }
      return await handleInvoicesRoute(req.method, url, body, auth!, supabase);
    }

    // Health check endpoint
    if (url.pathname === "/api/v1/health" || url.pathname === "/health") {
      return jsonResponse({
        status: "ok",
        timestamp: new Date().toISOString(),
        version: "1.0.0",
      });
    }

    // API documentation endpoint
    if (url.pathname === "/api/v1" || url.pathname === "/api/v1/") {
      return jsonResponse({
        name: "Oasis API Gateway",
        version: "1.0.0",
        endpoints: {
          "/api/v1/clients": ["GET", "POST", "PATCH", "DELETE"],
          "/api/v1/clients/:id": ["GET", "PATCH", "DELETE"],
          "/api/v1/products": ["GET", "POST", "PATCH", "DELETE"],
          "/api/v1/products/:id": ["GET", "PATCH", "DELETE"],
          "/api/v1/invoices": ["GET", "POST", "PATCH", "DELETE"],
          "/api/v1/invoices/:id": ["GET", "PATCH", "DELETE"],
          "/api/v1/health": ["GET"],
        },
        authentication: {
          methods: ["JWT", "API Key"],
          header: "Authorization: Bearer <token_or_key>",
        },
      });
    }

    return jsonResponse({ error: "Not found" }, 404);
  } catch (error) {
    console.error("[API Gateway] Error:", error);
    return jsonResponse(
      { error: "Internal server error", message: String(error) },
      500
    );
  }
});

function jsonResponse(data: any, status = 200): Response {
  return new Response(JSON.stringify(data), {
    status,
    headers: {
      "Content-Type": "application/json",
      "Access-Control-Allow-Origin": "*",
      "Cache-Control": "no-store, no-cache, must-revalidate",
    },
  });
}
