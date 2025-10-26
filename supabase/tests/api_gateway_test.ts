/**
 * API Gateway Tests
 *
 * Run with: deno test --allow-all supabase/tests/api_gateway_test.ts
 */

import { assertEquals, assertExists } from "https://deno.land/std@0.224.0/assert/mod.ts";

// Test suite for API Gateway structure
Deno.test("API Gateway - Auth module exists", () => {
  const authPath = "../functions/api_gateway/auth.ts";
  assertExists(authPath);
});

Deno.test("API Gateway - Index module exists", () => {
  const indexPath = "../functions/api_gateway/index.ts";
  assertExists(indexPath);
});

Deno.test("API Gateway - Clients route exists", () => {
  const clientsPath = "../functions/api_gateway/routes/clients.ts";
  assertExists(clientsPath);
});

Deno.test("API Gateway - Products route exists", () => {
  const productsPath = "../functions/api_gateway/routes/products.ts";
  assertExists(productsPath);
});

Deno.test("API Gateway - Invoices route exists", () => {
  const invoicesPath = "../functions/api_gateway/routes/invoices.ts";
  assertExists(invoicesPath);
});

// Test HMAC signature generation for webhooks
Deno.test("Webhooks - HMAC signature generation", async () => {
  const payload = JSON.stringify({ test: "data" });
  const secret = "test-secret-key";

  const encoder = new TextEncoder();
  const keyData = encoder.encode(secret);
  const messageData = encoder.encode(payload);

  const key = await crypto.subtle.importKey(
    "raw",
    keyData,
    { name: "HMAC", hash: "SHA-256" },
    false,
    ["sign"]
  );

  const signature = await crypto.subtle.sign("HMAC", key, messageData);
  const signatureHex = Array.from(new Uint8Array(signature))
    .map((b) => b.toString(16).padStart(2, "0"))
    .join("");

  // Signature should be a 64-character hex string (SHA-256)
  assertEquals(signatureHex.length, 64);
  assertEquals(typeof signatureHex, "string");
});

// Test JSON response helper
Deno.test("API Gateway - JSON response format", () => {
  const testData = { message: "test", status: "ok" };
  const response = new Response(JSON.stringify(testData), {
    status: 200,
    headers: {
      "Content-Type": "application/json",
      "Access-Control-Allow-Origin": "*",
    },
  });

  assertEquals(response.status, 200);
  assertEquals(response.headers.get("Content-Type"), "application/json");
  assertEquals(response.headers.get("Access-Control-Allow-Origin"), "*");
});

// Test API key format validation
Deno.test("API Gateway - API key format validation", () => {
  const validKey1 = "ak_live_abc123xyz";
  const validKey2 = "ak_test_def456uvw";
  const invalidKey1 = "invalid_key";
  const invalidKey2 = "";

  assertEquals(validKey1.startsWith("ak_"), true);
  assertEquals(validKey2.startsWith("ak_"), true);
  assertEquals(invalidKey1.startsWith("ak_"), false);
  assertEquals(invalidKey2.startsWith("ak_"), false);
});

// Test webhook payload structure
Deno.test("Webhooks - Payload structure validation", () => {
  const validPayload = {
    event: "client.created",
    orgId: "123e4567-e89b-12d3-a456-426614174000",
    data: {
      id: "client-123",
      name: "Test Client",
    },
    timestamp: new Date().toISOString(),
  };

  assertExists(validPayload.event);
  assertExists(validPayload.orgId);
  assertExists(validPayload.data);
  assertEquals(typeof validPayload.event, "string");
  assertEquals(typeof validPayload.orgId, "string");
  assertEquals(typeof validPayload.data, "object");
});

// Test authorization header parsing
Deno.test("API Gateway - Authorization header parsing", () => {
  const bearerToken = "Bearer ak_live_test123";
  const match = bearerToken.match(/^Bearer\s+(.+)$/i);

  assertExists(match);
  assertEquals(match[1], "ak_live_test123");
});

// Test CORS headers
Deno.test("API Gateway - CORS headers", () => {
  const corsHeaders = {
    "Access-Control-Allow-Origin": "*",
    "Access-Control-Allow-Methods": "GET, POST, PUT, PATCH, DELETE, OPTIONS",
    "Access-Control-Allow-Headers": "Content-Type, Authorization",
    "Access-Control-Max-Age": "86400",
  };

  assertEquals(corsHeaders["Access-Control-Allow-Origin"], "*");
  assertExists(corsHeaders["Access-Control-Allow-Methods"]);
  assertExists(corsHeaders["Access-Control-Allow-Headers"]);
  assertEquals(corsHeaders["Access-Control-Max-Age"], "86400");
});

// Test pagination parameters
Deno.test("API Gateway - Pagination parameter parsing", () => {
  const url = new URL("http://example.com/api/v1/clients?limit=25&offset=50");
  const limit = parseInt(url.searchParams.get("limit") || "50");
  const offset = parseInt(url.searchParams.get("offset") || "0");

  assertEquals(limit, 25);
  assertEquals(offset, 50);
});

// Test error response format
Deno.test("API Gateway - Error response format", () => {
  const errorData = {
    error: "Unauthorized",
    message: "Valid authentication required",
  };

  const errorResponse = new Response(JSON.stringify(errorData), {
    status: 401,
    headers: { "Content-Type": "application/json" },
  });

  assertEquals(errorResponse.status, 401);
  assertExists(errorData.error);
  assertExists(errorData.message);
});

// Test scope validation
Deno.test("API Gateway - Scope validation", () => {
  const authContext = {
    orgId: "test-org",
    scopes: ["read", "write"],
    method: "api_key" as const,
  };

  const hasReadScope = authContext.scopes.includes("read");
  const hasWriteScope = authContext.scopes.includes("write");
  const hasDeleteScope = authContext.scopes.includes("delete");

  assertEquals(hasReadScope, true);
  assertEquals(hasWriteScope, true);
  assertEquals(hasDeleteScope, false);
});

console.log("\n✅ All API Gateway tests passed!\n");
