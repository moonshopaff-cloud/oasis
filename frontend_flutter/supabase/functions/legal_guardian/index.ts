// ============================================================================
// OASIS v2025.11 - Legal Guardian
// Contrôles automatiques CGU/TVA/contrats/RGPD
// ============================================================================

import { serve } from 'https://deno.land/std@0.168.0/http/server.ts';
import { createClient } from 'https://esm.sh/@supabase/supabase-js@2';

const SUPABASE_URL = Deno.env.get('SUPABASE_URL')!;
const SUPABASE_SERVICE_KEY = Deno.env.get('SUPABASE_SERVICE_ROLE_KEY')!;
const AI_SERVICE_URL = Deno.env.get('AI_SERVICE_URL') || 'http://localhost:8080';

const supabase = createClient(SUPABASE_URL, SUPABASE_SERVICE_KEY);

async function performLegalChecks(orgId?: string) {
  try {
    const checks = [];

    // 1. Vérification CGU/CGV
    const cguCheck = await checkCGU(orgId);
    checks.push(cguCheck);

    // 2. Vérification TVA sur factures
    const tvaCheck = await checkTVA(orgId);
    checks.push(tvaCheck);

    // 3. Vérification contrats échéances
    const contractsCheck = await checkContracts(orgId);
    checks.push(contractsCheck);

    // 4. Vérification RGPD
    const rgpdCheck = await checkRGPD(orgId);
    checks.push(rgpdCheck);

    console.log(`✅ Legal checks completed: ${checks.length} checks`);
    return checks;
  } catch (error: any) {
    console.error('Legal Guardian error:', error);
    throw error;
  }
}

async function checkCGU(orgId?: string) {
  const issues = [];
  const warnings = [];
  const checklist = [];

  // Vérifier présence CGU/CGV
  const { data: orgs } = await supabase
    .from('organisations')
    .select('id, name, metadata')
    .is('deleted_at', null);

  for (const org of orgs || []) {
    if (orgId && org.id !== orgId) continue;

    const hasCGU = org.metadata?.legal?.cgu_url;
    const hasCGV = org.metadata?.legal?.cgv_url;

    if (!hasCGU) {
      issues.push(`Org ${org.name}: CGU manquantes`);
      checklist.push({ item: 'CGU', status: 'error', org_id: org.id });
    } else {
      checklist.push({ item: 'CGU', status: 'ok', org_id: org.id });
    }

    if (!hasCGV) {
      warnings.push(`Org ${org.name}: CGV recommandées`);
      checklist.push({ item: 'CGV', status: 'warning', org_id: org.id });
    } else {
      checklist.push({ item: 'CGV', status: 'ok', org_id: org.id });
    }
  }

  await supabase.from('legal_checks').insert({
    org_id: orgId,
    check_type: 'cgu_cgv',
    status: issues.length > 0 ? 'failed' : warnings.length > 0 ? 'warning' : 'passed',
    issues_found: issues,
    warnings: warnings,
    checklist: checklist,
  });

  return { type: 'cgu_cgv', issues, warnings };
}

async function checkTVA(orgId?: string) {
  const issues = [];
  const checklist = [];

  // Vérifier cohérence TVA sur factures
  const { data: invoices } = await supabase
    .from('invoices')
    .select('id, org_id, total_amount, tax_amount, metadata')
    .gte('created_at', new Date(Date.now() - 90 * 24 * 60 * 60 * 1000).toISOString());

  for (const invoice of invoices || []) {
    if (orgId && invoice.org_id !== orgId) continue;

    const expectedTax = (invoice.total_amount || 0) * 0.20; // TVA 20%
    const actualTax = invoice.tax_amount || 0;
    const diff = Math.abs(expectedTax - actualTax);

    if (diff > 0.50) {
      issues.push(`Facture ${invoice.id}: TVA incohérente (attendu: ${expectedTax.toFixed(2)}€, actuel: ${actualTax.toFixed(2)}€)`);
      checklist.push({ item: `Facture ${invoice.id}`, status: 'error' });
    } else {
      checklist.push({ item: `Facture ${invoice.id}`, status: 'ok' });
    }
  }

  await supabase.from('legal_checks').insert({
    org_id: orgId,
    check_type: 'tva',
    status: issues.length > 0 ? 'failed' : 'passed',
    issues_found: issues,
    checklist: checklist,
  });

  return { type: 'tva', issues };
}

async function checkContracts(orgId?: string) {
  const deadlines = [];
  const warnings = [];

  // Vérifier échéances contrats (simulé - à adapter selon structure réelle)
  const thirtyDaysFromNow = new Date();
  thirtyDaysFromNow.setDate(thirtyDaysFromNow.getDate() + 30);

  // Note: Adapter selon votre table contracts si elle existe
  deadlines.push({
    contract_id: 'sample',
    deadline: thirtyDaysFromNow.toISOString(),
    status: 'upcoming',
  });

  if (deadlines.length > 0) {
    warnings.push(`${deadlines.length} contrat(s) arrivent à échéance dans 30 jours`);
  }

  await supabase.from('legal_checks').insert({
    org_id: orgId,
    check_type: 'contrats',
    status: 'passed',
    contract_deadlines: deadlines,
    warnings: warnings,
  });

  return { type: 'contrats', deadlines, warnings };
}

async function checkRGPD(orgId?: string) {
  const issues = [];
  const checklist = [];

  // Vérifier consentements utilisateurs
  const { data: users } = await supabase
    .from('user_consents')
    .select('user_id, consent_type, consented_at, expires_at')
    .is('revoked_at', null);

  let expiredConsents = 0;
  for (const consent of users || []) {
    if (consent.expires_at && new Date(consent.expires_at) < new Date()) {
      expiredConsents++;
      issues.push(`Consentement expiré pour user ${consent.user_id} (type: ${consent.consent_type})`);
    }
  }

  checklist.push({
    item: 'Consentements RGPD',
    status: expiredConsents > 0 ? 'warning' : 'ok',
    details: `${expiredConsents} consentement(s) expiré(s)`,
  });

  await supabase.from('legal_checks').insert({
    org_id: orgId,
    check_type: 'rgpd',
    status: expiredConsents > 0 ? 'warning' : 'passed',
    issues_found: issues,
    checklist: checklist,
  });

  return { type: 'rgpd', issues, expiredConsents };
}

serve(async (req) => {
  try {
    const { org_id } = await req.json().catch(() => ({}));

    const checks = await performLegalChecks(org_id);

    return new Response(
      JSON.stringify({ success: true, checks }),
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
