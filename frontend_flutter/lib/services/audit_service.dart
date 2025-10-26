import 'package:oasis/services/supabase_service.dart';

class AuditService {
  AuditService._();

  static Future<void> log({
    required String action,
    required String entity,
    String? entityId,
    Map<String, dynamic>? details,
    String? orgId,
  }) async {
    if (SupabaseService.isSimulated) return;
    final client = SupabaseService.clientOrNull;
    if (client == null) return;

    final user = client.auth.currentUser;
    final payload = <String, dynamic>{
      'org_id': orgId ?? user?.userMetadata?['org_id'],
      'user_id': user?.id,
      'action': action,
      'entity': entity,
      'entity_id': entityId,
      'details': details,
    }..removeWhere((key, value) => value == null);

    await client.from('audit_log').insert(payload);
  }
}
