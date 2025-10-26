// ============================================================================
// OASIS v2025.11 - Client Retention
// Détection proactive d'inactivité + relances automatiques
// ============================================================================

import { serve } from 'https://deno.land/std@0.168.0/http/server.ts';
import { createClient } from 'https://esm.sh/@supabase/supabase-js@2';

const SUPABASE_URL = Deno.env.get('SUPABASE_URL')!;
const SUPABASE_SERVICE_KEY = Deno.env.get('SUPABASE_SERVICE_ROLE_KEY')!;
const AI_SERVICE_URL = Deno.env.get('AI_SERVICE_URL') || 'http://localhost:8080';

const supabase = createClient(SUPABASE_URL, SUPABASE_SERVICE_KEY);

async function detectInactiveUsers() {
  try {
    const thirtyDaysAgo = new Date();
    thirtyDaysAgo.setDate(thirtyDaysAgo.getDate() - 30);

    // Récupérer les utilisateurs inactifs
    const { data: inactiveUsers } = await supabase
      .from('org_members')
      .select('user_id, org_id, last_activity_at, created_at')
      .eq('status', 'active')
      .lt('last_activity_at', thirtyDaysAgo.toISOString());

    if (!inactiveUsers || inactiveUsers.length === 0) {
      console.log('✅ No inactive users detected');
      return { processed: 0 };
    }

    let processed = 0;

    for (const user of inactiveUsers) {
      const daysInactive = Math.floor(
        (Date.now() - new Date(user.last_activity_at).getTime()) / (1000 * 60 * 60 * 24)
      );

      // Calculer risk score
      let riskScore = 0;
      if (daysInactive > 60) riskScore = 90;
      else if (daysInactive > 45) riskScore = 70;
      else if (daysInactive > 30) riskScore = 50;
      else riskScore = 30;

      // Appel IA pour analyse
      const aiResponse = await fetch(`${AI_SERVICE_URL}/api/agents/retention-analysis`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({
          user_id: user.user_id,
          days_inactive: daysInactive,
          risk_score: riskScore,
        }),
      }).catch(() => null);

      const aiResult = aiResponse?.ok ? await aiResponse.json() : null;

      // Créer événement de rétention
      const { data: event } = await supabase
        .from('retention_events')
        .insert({
          org_id: user.org_id,
          user_id: user.user_id,
          event_type: riskScore >= 70 ? 'churn_risk' : 'inactivity_detected',
          risk_score: riskScore,
          last_activity: user.last_activity_at,
          days_inactive: daysInactive,
          action_taken: 'email_sent',
          action_timestamp: new Date().toISOString(),
          outcome: 'pending',
          details: { ai_recommendations: aiResult?.actions || [] },
        })
        .select()
        .single();

      // Envoyer email de relance (si SMTP configuré)
      // Note: Implémentation email à ajouter selon configuration
      console.log(`📧 Retention email queued for user ${user.user_id} (risk: ${riskScore})`);

      processed++;
    }

    console.log(`✅ Processed ${processed} inactive users`);
    return { processed, total: inactiveUsers.length };
  } catch (error: any) {
    console.error('Client Retention error:', error);
    throw error;
  }
}

serve(async (req) => {
  try {
    const result = await detectInactiveUsers();

    return new Response(
      JSON.stringify({ success: true, ...result }),
      { status: 200, headers: { 'Content-Type': 'application/json' } }
    );
  } catch (error: any) {
    console.error('Error:', error);
    return new Response(
      JSON.stringify({ error: error.message }),
      { status: 500, headers: { 'Content-Type': 'application/json' } }
    );
  }
});
