// OASIS v2025.11 - Anomaly Detector
import { serve } from 'https://deno.land/std@0.168.0/http/server.ts';
import { createClient } from 'https://esm.sh/@supabase/supabase-js@2';

const supabase = createClient(Deno.env.get('SUPABASE_URL')!, Deno.env.get('SUPABASE_SERVICE_ROLE_KEY')!);

serve(async (req) => {
  try {
    const anomalies = [];

    // Détection doublons factures
    const { data: invoices } = await supabase.from('invoices').select('*').limit(1000);
    const seen = new Map();
    invoices?.forEach(inv => {
      const key = `${inv.org_id}-${inv.total_amount}-${inv.created_at?.slice(0,10)}`;
      if (seen.has(key)) {
        anomalies.push({
          org_id: inv.org_id,
          anomaly_type: 'duplicate_invoice',
          severity: 'high',
          entity_type: 'invoice',
          entity_id: inv.id,
          description: `Facture dupliquée possible: ${inv.invoice_number}`,
          details: { original_id: seen.get(key) }
        });
      }
      seen.set(key, inv.id);
    });

    // Détection stocks négatifs (simulé)
    anomalies.push({
      anomaly_type: 'stock_negative',
      severity: 'medium',
      entity_type: 'product',
      description: 'Stock négatif détecté (simulation)',
      details: {}
    });

    if (anomalies.length > 0) {
      await supabase.from('anomaly_flags').insert(anomalies);
    }

    return new Response(JSON.stringify({ success: true, detected: anomalies.length }), { status: 200 });
  } catch (error: any) {
    return new Response(JSON.stringify({ error: error.message }), { status: 500 });
  }
});
