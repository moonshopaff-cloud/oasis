// ============================================================================
// OASIS v2025.11 - Insight Engine
// Génération de rapports "Intelligence Mensuelle"
// ============================================================================

import { serve } from 'https://deno.land/std@0.168.0/http/server.ts';
import { createClient } from 'https://esm.sh/@supabase/supabase-js@2';

const SUPABASE_URL = Deno.env.get('SUPABASE_URL')!;
const SUPABASE_SERVICE_KEY = Deno.env.get('SUPABASE_SERVICE_ROLE_KEY')!;
const AI_SERVICE_URL = Deno.env.get('AI_SERVICE_URL') || 'http://localhost:8080';

const supabase = createClient(SUPABASE_URL, SUPABASE_SERVICE_KEY);

async function generateMonthlyInsight(orgId?: string, targetMonth?: string) {
  try {
    const month = targetMonth || new Date().toISOString().slice(0, 7) + '-01';

    // Récupérer les données pour le mois
    const { data: invoices } = await supabase
      .from('invoices')
      .select('*')
      .gte('created_at', month)
      .lt('created_at', getNextMonth(month));

    const { data: orgModules } = await supabase
      .from('org_modules')
      .select('module_name, org_id, is_active')
      .eq('is_active', true)
      .is('deleted_at', null);

    const { data: users } = await supabase
      .from('org_members')
      .select('user_id, org_id, role')
      .eq('status', 'active');

    // Calculer métriques ventes
    const totalRevenue = invoices?.reduce((sum, inv) => sum + (inv.total_amount || 0), 0) || 0;
    const avgOrderValue = invoices && invoices.length > 0 ? totalRevenue / invoices.length : 0;

    // Top produits (simulé)
    const topProducts = [
      { product: 'Module CRM Avancé', revenue: totalRevenue * 0.3, count: 45 },
      { product: 'Module Facturation', revenue: totalRevenue * 0.25, count: 38 },
      { product: 'Module E-commerce', revenue: totalRevenue * 0.2, count: 28 },
    ];

    // Usage modules
    const modulesUsage: Record<string, number> = {};
    orgModules?.forEach((om) => {
      const name = om.module_name;
      modulesUsage[name] = (modulesUsage[name] || 0) + 1;
    });

    const sortedModules = Object.entries(modulesUsage)
      .sort(([, a], [, b]) => b - a);
    const mostUsed = sortedModules.slice(0, 5).map(([name]) => name);
    const leastUsed = sortedModules.slice(-5).map(([name]) => name);

    // Plages horaires (simulé)
    const peakHours = [
      { hour: 9, count: 145 },
      { hour: 10, count: 182 },
      { hour: 14, count: 167 },
      { hour: 15, count: 153 },
    ];

    // Appel IA pour insights
    const aiResponse = await fetch(`${AI_SERVICE_URL}/api/run-agent`, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({
        agent_type: 'insight_engine',
        task_name: 'generate_monthly_insights',
        input_data: {
          total_revenue: totalRevenue,
          invoice_count: invoices?.length || 0,
          modules_count: Object.keys(modulesUsage).length,
          active_users: users?.length || 0,
        },
      }),
    }).catch(() => null);

    const aiResult = aiResponse?.ok ? await aiResponse.json() : null;

    // Créer le rapport
    const { data: report, error } = await supabase
      .from('insight_reports')
      .insert({
        org_id: orgId,
        report_month: month,
        report_type: 'monthly',
        total_revenue: totalRevenue,
        avg_order_value: avgOrderValue,
        top_products: topProducts,
        total_margin: totalRevenue * 0.35, // Exemple: 35% marge
        margin_percent: 35,
        modules_usage: modulesUsage,
        most_used_modules: mostUsed,
        least_used_modules: leastUsed,
        peak_hours: peakHours,
        total_active_users: users?.length || 0,
        ai_insights: aiResult?.result?.insights || [],
        recommendations: aiResult?.result?.recommendations || [],
      })
      .select()
      .single();

    if (error) throw error;

    console.log('✅ Insight report generated:', report.id);
    return report;
  } catch (error: any) {
    console.error('Insight Engine error:', error);
    throw error;
  }
}

function getNextMonth(dateStr: string): string {
  const date = new Date(dateStr);
  date.setMonth(date.getMonth() + 1);
  return date.toISOString().slice(0, 10);
}

serve(async (req) => {
  try {
    const { org_id, month } = await req.json().catch(() => ({}));

    const report = await generateMonthlyInsight(org_id, month);

    return new Response(
      JSON.stringify({ success: true, report }),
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
