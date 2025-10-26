import { createClient, SupabaseClient } from "https://cdn.jsdelivr.net/npm/@supabase/supabase-js@2.46.0/+esm";

export interface AuthContext {
  orgId: string;
  userId?: string;
  scopes: string[];
  method: "jwt" | "api_key";
}

/**
 * Validate API key from Authorization header
 */
export async function validateApiKey(
  authorization: string,
  supabase: SupabaseClient
): Promise<AuthContext | null> {
  // Expected format: "Bearer ak_live_..."
  const match = authorization.match(/^Bearer\s+(.+)$/i);
  if (!match) return null;

  const apiKey = match[1];

  // API keys should start with ak_live_ or ak_test_
  if (!apiKey.startsWith("ak_")) return null;

  try {
    // In production, we'd hash the key and look up by key_hash
    // For now, we'll use a simpler approach with key_prefix matching
    const keyPrefix = apiKey.substring(0, Math.min(16, apiKey.length));

    const { data, error } = await supabase
      .from("api_keys")
      .select("id, org_id, scopes, is_active, expires_at")
      .eq("key_prefix", keyPrefix)
      .eq("is_active", true)
      .maybeSingle();

    if (error || !data) {
      console.log("[Auth] API key not found or inactive");
      return null;
    }

    // Check expiration
    if (data.expires_at && new Date(data.expires_at) < new Date()) {
      console.log("[Auth] API key expired");
      return null;
    }

    // Update last_used_at (fire and forget)
    supabase
      .from("api_keys")
      .update({ last_used_at: new Date().toISOString() })
      .eq("id", data.id)
      .then();

    return {
      orgId: data.org_id,
      scopes: data.scopes || ["read"],
      method: "api_key",
    };
  } catch (err) {
    console.error("[Auth] Error validating API key:", err);
    return null;
  }
}

/**
 * Validate JWT from Authorization header
 */
export async function validateJwt(
  authorization: string,
  supabase: SupabaseClient
): Promise<AuthContext | null> {
  // Expected format: "Bearer <jwt_token>"
  const match = authorization.match(/^Bearer\s+(.+)$/i);
  if (!match) return null;

  const token = match[1];

  try {
    // Verify JWT using Supabase auth
    const { data: { user }, error } = await supabase.auth.getUser(token);

    if (error || !user) {
      console.log("[Auth] Invalid JWT");
      return null;
    }

    // Get user's org_id from user_roles
    const { data: roleData, error: roleError } = await supabase
      .from("user_roles")
      .select("org_id, role")
      .eq("user_id", user.id)
      .maybeSingle();

    if (roleError || !roleData) {
      console.log("[Auth] User has no org membership");
      return null;
    }

    // JWT users have full access (all scopes)
    return {
      orgId: roleData.org_id,
      userId: user.id,
      scopes: ["read", "write", "delete"],
      method: "jwt",
    };
  } catch (err) {
    console.error("[Auth] Error validating JWT:", err);
    return null;
  }
}

/**
 * Authenticate request from Authorization header
 * Tries JWT first, then API key
 */
export async function authenticate(
  request: Request,
  supabase: SupabaseClient
): Promise<AuthContext | null> {
  const authorization = request.headers.get("Authorization");

  if (!authorization) {
    console.log("[Auth] No Authorization header");
    return null;
  }

  // Try JWT first (more common for web apps)
  const jwtAuth = await validateJwt(authorization, supabase);
  if (jwtAuth) {
    console.log(`[Auth] Authenticated via JWT - org: ${jwtAuth.orgId}`);
    return jwtAuth;
  }

  // Try API key
  const apiKeyAuth = await validateApiKey(authorization, supabase);
  if (apiKeyAuth) {
    console.log(`[Auth] Authenticated via API key - org: ${apiKeyAuth.orgId}`);
    return apiKeyAuth;
  }

  console.log("[Auth] Authentication failed");
  return null;
}

/**
 * Check if auth context has required scope
 */
export function hasScope(auth: AuthContext, requiredScope: string): boolean {
  return auth.scopes.includes(requiredScope) || auth.scopes.includes("*");
}

/**
 * Require authentication middleware
 */
export function requireAuth(
  auth: AuthContext | null,
  requiredScope?: string
): { error?: Response } {
  if (!auth) {
    return {
      error: new Response(
        JSON.stringify({
          error: "Unauthorized",
          message: "Valid authentication required",
        }),
        {
          status: 401,
          headers: { "Content-Type": "application/json" },
        }
      ),
    };
  }

  if (requiredScope && !hasScope(auth, requiredScope)) {
    return {
      error: new Response(
        JSON.stringify({
          error: "Forbidden",
          message: `Required scope: ${requiredScope}`,
        }),
        {
          status: 403,
          headers: { "Content-Type": "application/json" },
        }
      ),
    };
  }

  return {};
}
