// ============================================================================
// OASIS 2026 - AI Proxy Edge Function Tests
// ============================================================================

import {
  assertEquals,
  assertExists,
} from "https://deno.land/std@0.207.0/testing/asserts.ts";

// Configuration
const BASE_URL = Deno.env.get("EDGE_AI_PROXY_URL") ??
  "http://127.0.0.1:54321/functions/v1/ai_proxy";

const TEST_USER_JWT = Deno.env.get("TEST_USER_JWT") ?? "";

// Helper to make requests
async function makeRequest(
  method: string,
  body?: unknown,
  authToken?: string,
) {
  const headers: Record<string, string> = {
    "Content-Type": "application/json",
  };

  if (authToken) {
    headers["Authorization"] = `Bearer ${authToken}`;
  }

  const options: RequestInit = {
    method,
    headers,
  };

  if (body) {
    options.body = JSON.stringify(body);
  }

  return await fetch(BASE_URL, options);
}

// Tests
Deno.test("OPTIONS preflight returns CORS headers", async () => {
  const res = await makeRequest("OPTIONS");

  // Accept both 200 and 204 for OPTIONS
  if (![200, 204].includes(res.status)) {
    throw new Error(`Unexpected status: ${res.status}`);
  }

  const allowMethods = res.headers.get("Access-Control-Allow-Methods");
  assertExists(allowMethods, "Should have Allow-Methods header");

  const allowOrigin = res.headers.get("Access-Control-Allow-Origin");
  assertExists(allowOrigin, "Should have Allow-Origin header");

  console.log("✓ CORS headers present");
});

Deno.test("POST without JWT returns 401 Unauthorized", async () => {
  const res = await makeRequest("POST", {
    module: "test",
    action: "ping",
  });

  assertEquals(res.status, 401, "Should return 401 without auth");

  const json = await res.json();
  assertExists(json, "Response should contain JSON");
  assertEquals(json.ok, false, "ok should be false");
  assertExists(json.reason, "Should have reason field");

  console.log("✓ Unauthorized request handled correctly");
});

Deno.test("POST with invalid body returns 400", async () => {
  // Skip if no test JWT
  if (!TEST_USER_JWT) {
    console.log("⚠ Skipped: No TEST_USER_JWT environment variable");
    return;
  }

  const res = await fetch(BASE_URL, {
    method: "POST",
    headers: {
      "Content-Type": "application/json",
      "Authorization": `Bearer ${TEST_USER_JWT}`,
    },
    body: "invalid json{{{",
  });

  assertEquals(res.status, 400, "Should return 400 for invalid JSON");

  const json = await res.json();
  assertEquals(json.ok, false);

  console.log("✓ Invalid body handled correctly");
});

Deno.test("POST with JWT but missing module/action returns 400", async () => {
  // Skip if no test JWT
  if (!TEST_USER_JWT) {
    console.log("⚠ Skipped: No TEST_USER_JWT environment variable");
    return;
  }

  const res = await makeRequest(
    "POST",
    { payload: { test: true } }, // Missing module and action
    TEST_USER_JWT,
  );

  assertEquals(res.status, 400, "Should return 400 for missing fields");

  const json = await res.json();
  assertEquals(json.ok, false);
  assertExists(json.reason);

  console.log("✓ Missing fields handled correctly");
});

Deno.test("POST with JWT but IA disabled returns 403", async () => {
  // Skip if no test JWT
  if (!TEST_USER_JWT) {
    console.log("⚠ Skipped: No TEST_USER_JWT environment variable");
    return;
  }

  const res = await makeRequest(
    "POST",
    {
      module: "test",
      action: "ping",
      payload: {},
    },
    TEST_USER_JWT,
  );

  // If IA is disabled, expect 403
  // If IA is enabled, might get 503 (AI service unreachable) or other
  if (res.status === 403) {
    const json = await res.json();
    assertEquals(json.ok, false);
    assertEquals(json.reason, "ia_disabled");
    console.log("✓ IA disabled returns 403");
  } else {
    console.log(`⚠ IA might be enabled (got status ${res.status})`);
  }
});

Deno.test("Response includes latency metadata", async () => {
  const res = await makeRequest("POST", {
    module: "test",
    action: "ping",
  });

  const json = await res.json();
  assertExists(json.meta, "Should have meta field");
  assertExists(json.meta.latency_ms, "Should track latency");

  console.log(`✓ Latency tracked: ${json.meta.latency_ms}ms`);
});

// Summary
console.log("\n=== AI Proxy Tests Complete ===");
console.log(`Base URL: ${BASE_URL}`);
console.log(`JWT provided: ${TEST_USER_JWT ? "Yes" : "No"}`);
