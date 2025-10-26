import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:oasis/providers/auth_provider.dart';
import 'package:oasis/services/supabase_service.dart';

final featureFlagsProvider = FutureProvider<Map<String, bool>>((ref) async {
  final auth = ref.watch(authControllerProvider);
  if (auth == null) return const {};

  if (SupabaseService.isSimulated) {
    return const {
      'org_identity': true,
      'catalog_basic': true,
      'crm_basic': true,
      'doc_lite': true,
      'notif_core': true,
      'ia_assist': false,
    };
  }

  final client = SupabaseService.clientOrNull;
  if (client == null || auth.orgId == null) return const {};

  final response = await client
      .from('features_flags')
      .select('flag, value')
      .eq('org_id', auth.orgId!);

  return {
    for (final row in SupabaseService.dataList(response))
      row['flag'] as String:
          (row['value'] as Map<String, dynamic>?)?['enabled'] as bool? ?? false,
  };
});
