import 'package:oasis/services/audit_service.dart';
import 'package:oasis/services/supabase_service.dart';

class OrganisationService {
  static Future<String> createOrganisation({
    required String name,
    String? siret,
    String? vatNumber,
    Map<String, dynamic>? address,
    String currency = 'EUR',
    String? legalMentions,
  }) async {
    if (SupabaseService.isSimulated) {
      return 'simulated-org';
    }

    final client = SupabaseService.clientOrNull;
    final userId = client?.auth.currentUser?.id;
    if (userId == null || client == null) {
      throw StateError('Utilisateur non authentifie');
    }

    final insertResponse = await client
        .from('organisations')
        .insert({
          'name': name,
          'siret': siret,
          'vat_number': vatNumber,
          'address': address,
          'currency': currency,
          'legal_mentions': legalMentions,
          'owner_user_id': userId,
        })
        .select('id')
        .single();

    final insertData = SupabaseService.dataMap(insertResponse);
    if (insertData == null) {
      throw StateError('Creation de l\'organisation invalide (id manquant)');
    }

    final orgId = insertData['id'] as String;

    await client.from('org_members').insert({
      'org_id': orgId,
      'user_id': userId,
      'role': 'owner',
      'status': 'active',
    });

    final modules = SupabaseService.dataList(
      await client.from('modules').select('id').eq('kind', 'core'),
    );

    if (modules.isNotEmpty) {
      await client.from('organisation_modules').upsert([
        for (final module in modules)
          {
            'org_id': orgId,
            'module_id': module['id'],
            'status': 'active',
            'activated_at': DateTime.now().toIso8601String(),
          }
      ]);
    }

    await AuditService.log(
      action: 'organisation.created',
      entity: 'organisation',
      entityId: orgId,
      details: {
        'name': name,
        'siret': siret,
        'vatNumber': vatNumber,
        'currency': currency,
      },
      orgId: orgId,
    );

    return orgId;
  }

  static Future<void> updateOrganisationSettings({
    required String orgId,
    required String language,
    required String timezone,
    required String legalMentions,
    required bool notificationsEnabled,
    required bool aiAutomationEnabled,
  }) async {
    if (SupabaseService.isSimulated) {
      return;
    }

    final client = SupabaseService.clientOrNull;
    if (client == null) {
      throw StateError('Supabase non initialise');
    }

    await client.from('organisations').update({
      'locale': language,
      'timezone': timezone,
      'legal_mentions': legalMentions,
      'notify_critical_events': notificationsEnabled,
      'ai_automation_enabled': aiAutomationEnabled,
    }).eq('id', orgId);

    await AuditService.log(
      action: 'organisation.preferences_updated',
      entity: 'organisation',
      entityId: orgId,
      details: {
        'language': language,
        'timezone': timezone,
        'notifications_enabled': notificationsEnabled,
        'ai_automation_enabled': aiAutomationEnabled,
      },
      orgId: orgId,
    );
  }
}
