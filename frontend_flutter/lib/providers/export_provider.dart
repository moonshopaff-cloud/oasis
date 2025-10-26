import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:oasis/providers/auth_provider.dart';
import 'package:oasis/services/supabase_service.dart';

class ExportController {
  ExportController(this._ref);

  final Ref _ref;

  Future<String> exportCsv(String entity) async {
    final auth = _ref.read(authControllerProvider);
    if (auth == null) return 'Utilisateur non authentifie.';

    if (SupabaseService.isSimulated) {
      return 'Export ${entity.toUpperCase()} simule.';
    }

    final client = SupabaseService.clientOrNull;
    if (client == null || auth.orgId == null) {
      return 'Export indisponible.';
    }

    await client.functions.invoke('export_csv', body: {
      'entity': entity,
      'orgId': auth.orgId,
    });
    return 'Export ${entity.toUpperCase()} en file d\'attente.';
  }
}

final exportControllerProvider = Provider<ExportController>((ref) {
  return ExportController(ref);
});
