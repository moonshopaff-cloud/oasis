import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:oasis/modules/clients/data/clients_repository.dart';
import 'package:oasis/modules/clients/domain/client_summary.dart';
import 'package:oasis/providers/auth_provider.dart';
import 'package:oasis/services/supabase_service.dart';

final clientsRepositoryProvider = Provider<ClientsRepository>((ref) {
  return ClientsRepository();
});

final clientsProvider =
    FutureProvider.autoDispose<List<ClientSummary>>((ref) async {
  final auth = ref.watch(authControllerProvider);
  if (auth == null) return const [];

  if (auth.orgId == null) return const [];

  final repository = ref.watch(clientsRepositoryProvider);
  return repository.fetchClients(
    orgId: auth.orgId!,
    simulated: SupabaseService.isSimulated,
  );
});
