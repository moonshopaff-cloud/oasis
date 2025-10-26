// ============================================================================
// Oasis Universe IA v2026.1 - AI Proxy Edge Function
// Feature-flagged AI routing with quota enforcement and detailed logging.
// ============================================================================

import { serve } from 'https://deno.land/std@0.168.0/http/server.ts'
import { createClient } from 'https://esm.sh/@supabase/supabase-js@2.38.4'

const SUPABASE_URL = Deno.env.get('SUPABASE_URL')
const SUPABASE_ANON_KEY = Deno.env.get('SUPABASE_ANON_KEY')
const AI_BASE_URL =
  (Deno.env.get('AI_BASE_URL') || 'http://localhost:8000').replace(/\/$/, '')
const IA_FEATURE_ENABLED =
  (Deno.env.get('IA_FEATURE_ENABLED') || '').toLowerCase() === 'true'

if (!SUPABASE_URL || !SUPABASE_ANON_KEY) {
  console.error('Missing Supabase configuration for ai_proxy function.')
}

const corsHeaders = {
  'Access-Control-Allow-Origin': '*',
  'Access-Control-Allow-Methods': 'POST, OPTIONS',
  'Access-Control-Allow-Headers':
    'authorization, x-client-info, apikey, content-type',
}

interface AIProxyRequest {
  module: string
  action: string
  payload?: Record<string, unknown>
}

interface AIProxyResponse {
  ok: boolean
  result?: unknown
  reason?: string
  meta?: Record<string, unknown>
}

interface LogCallInput {
  supabase: ReturnType<typeof createClient>
  orgId: string
  userId: string
  module: string
  action: string
  payload: unknown
  success: boolean
  reason?: string
  output?: unknown
  latencyMs: number
  extraMeta?: Record<string, unknown>
}

const jsonResponse = (status: number, body: AIProxyResponse) =>
  new Response(JSON.stringify(body), {
    status,
    headers: { ...corsHeaders, 'Content-Type': 'application/json' },
  })

const safeStringify = (value: unknown) => {
  try {
    return JSON.stringify(value ?? {})
  } catch (error) {
    console.error('Failed to stringify payload/output', error)
    return JSON.stringify({ error: 'unserializable_payload' })
  }
}

const logCall = async ({
  supabase,
  orgId,
  userId,
  module,
  action,
  payload,
  success,
  reason,
  output,
  latencyMs,
  extraMeta,
}: LogCallInput) => {
  try {
    const insertPayload: Record<string, unknown> = {
      org_id: orgId,
      user_id: userId,
      module,
      action,
      prompt: safeStringify(payload),
      success,
      reason,
      latency_ms: latencyMs,
    }

    if (output !== undefined) {
      insertPayload.output = safeStringify(output)
    }

    if (extraMeta) {
      insertPayload.metadata = extraMeta
    }

    await supabase.from('ai_calls_log').insert(insertPayload)
  } catch (error) {
    console.error('Failed to persist ai_calls_log entry', error)
  }
}

serve(async (req) => {
  if (req.method === 'OPTIONS') {
    return new Response('ok', { headers: corsHeaders })
  }

  const startedAt = Date.now()
  const latency = () => Date.now() - startedAt

  try {
    const authHeader = req.headers.get('Authorization')
    if (!authHeader) {
      return jsonResponse(401, {
        ok: false,
        reason: 'missing_auth',
        meta: { latency_ms: latency() },
      })
    }

    const supabase = createClient(SUPABASE_URL!, SUPABASE_ANON_KEY!, {
      global: { headers: { Authorization: authHeader } },
    })

    const {
      data: { user },
      error: userError,
    } = await supabase.auth.getUser()

    if (userError || !user) {
      return jsonResponse(401, {
        ok: false,
        reason: 'invalid_token',
        meta: { latency_ms: latency() },
      })
    }

    const { data: orgMember, error: orgError } = await supabase
      .from('org_members')
      .select('org_id')
      .eq('user_id', user.id)
      .is('deleted_at', null)
      .maybeSingle()

    if (orgError || !orgMember?.org_id) {
      return jsonResponse(403, {
        ok: false,
        reason: 'no_org_membership',
        meta: { latency_ms: latency() },
      })
    }

    let requestBody: AIProxyRequest
    try {
      requestBody = await req.json()
    } catch {
      await logCall({
        supabase,
        orgId: orgMember.org_id,
        userId: user.id,
        module: '__invalid__',
        action: '__invalid__',
        payload: {},
        success: false,
        reason: 'invalid_body',
        latencyMs: latency(),
      })
      return jsonResponse(400, {
        ok: false,
        reason: 'invalid_body',
        meta: { latency_ms: latency() },
      })
    }

    const module = requestBody.module?.trim()
    const action = requestBody.action?.trim()
    const payload = requestBody.payload ?? {}

    if (!module || !action) {
      await logCall({
        supabase,
        orgId: orgMember.org_id,
        userId: user.id,
        module: module || '__missing__',
        action: action || '__missing__',
        payload,
        success: false,
        reason: 'missing_module_or_action',
        latencyMs: latency(),
      })
      return jsonResponse(400, {
        ok: false,
        reason: 'missing_module_or_action',
        meta: { latency_ms: latency() },
      })
    }

    if (!IA_FEATURE_ENABLED) {
      await logCall({
        supabase,
        orgId: orgMember.org_id,
        userId: user.id,
        module,
        action,
        payload,
        success: false,
        reason: 'ia_disabled',
        latencyMs: latency(),
      })

      return jsonResponse(403, {
        ok: false,
        reason: 'ia_disabled',
        meta: { latency_ms: latency() },
      })
    }

    const { data: quotaRow, error: quotaError } = await supabase
      .from('org_ai_quota')
      .select('monthly_quota, used_this_month')
      .eq('org_id', orgMember.org_id)
      .maybeSingle()

    if (quotaError && quotaError.code !== 'PGRST116') {
      console.error('org_ai_quota query failed', quotaError)
    }

    let quota = quotaRow
    if (!quotaRow) {
      const { error: insertQuotaError } = await supabase
        .from('org_ai_quota')
        .insert({ org_id: orgMember.org_id })
      if (insertQuotaError) {
        console.error('Failed to seed org_ai_quota', insertQuotaError)
      }
      quota = { monthly_quota: 5000, used_this_month: 0 }
    }

    const used = quota?.used_this_month ?? 0
    const limit = quota?.monthly_quota ?? 5000

    if (used >= limit) {
      const currentLatency = latency()
      await logCall({
        supabase,
        orgId: orgMember.org_id,
        userId: user.id,
        module,
        action,
        payload,
        success: false,
        reason: 'quota_exceeded',
        latencyMs: currentLatency,
        extraMeta: { quota: { used, limit } },
      })

      return jsonResponse(429, {
        ok: false,
        reason: 'quota_exceeded',
        meta: {
          latency_ms: currentLatency,
          quota: { used, limit },
        },
      })
    }

    const endpoint = `${AI_BASE_URL}/api/${encodeURIComponent(
      module,
    )}/${encodeURIComponent(action)}`

    try {
      const aiResponse = await fetch(endpoint, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: safeStringify(payload),
      })

      const rawBody = await aiResponse.text()
      let parsedBody: unknown = null
      if (rawBody) {
        try {
          parsedBody = JSON.parse(rawBody)
        } catch {
          parsedBody = rawBody
        }
      }

      const currentLatency = latency()
      const success = aiResponse.ok

      await logCall({
        supabase,
        orgId: orgMember.org_id,
        userId: user.id,
        module,
        action,
        payload,
        success,
        reason: success ? undefined : 'ai_error',
        output: parsedBody,
        latencyMs: currentLatency,
        extraMeta: { status: aiResponse.status },
      })

      if (success) {
        const { error: quotaUpdateError } = await supabase
          .from('org_ai_quota')
          .update({ used_this_month: used + 1 })
          .eq('org_id', orgMember.org_id)

        if (quotaUpdateError) {
          console.error('Failed to update org_ai_quota usage', quotaUpdateError)
        }

        return jsonResponse(aiResponse.status, {
          ok: true,
          result: parsedBody,
          meta: {
            latency_ms: currentLatency,
            quota: { used: used + 1, limit },
          },
        })
      }

      return jsonResponse(aiResponse.status, {
        ok: false,
        reason: 'ai_error',
        result: parsedBody,
        meta: { latency_ms: currentLatency },
      })
    } catch (error) {
      const currentLatency = latency()
      console.error('AI proxy fetch error', error)

      await logCall({
        supabase,
        orgId: orgMember.org_id,
        userId: user.id,
        module,
        action,
        payload,
        success: false,
        reason: 'ai_service_unreachable',
        latencyMs: currentLatency,
      })

      return jsonResponse(503, {
        ok: false,
        reason: 'ai_service_unreachable',
        meta: { latency_ms: currentLatency },
      })
    }
  } catch (error) {
    console.error('AI proxy unexpected error', error)
    return jsonResponse(500, {
      ok: false,
      reason: 'internal_error',
      meta: { latency_ms: latency() },
    })
  }
})

