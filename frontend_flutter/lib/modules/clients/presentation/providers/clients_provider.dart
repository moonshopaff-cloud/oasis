import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:oasis/modules/clients/clients_injection.dart';
import 'package:oasis/modules/clients/domain/entities/client_summary.dart';
import 'package:oasis/modules/clients/domain/usecases/create_client.dart';
import 'package:oasis/modules/clients/domain/usecases/delete_client.dart';
import 'package:oasis/modules/clients/domain/usecases/list_clients.dart';
import 'package:oasis/modules/clients/domain/usecases/update_client.dart';
import 'package:oasis/providers/auth_provider.dart';
import 'package:oasis/services/supabase_service.dart';

final listClientsUseCaseProvider = Provider<ListClients>((ref) {
  final repository = ref.watch(clientsRepositoryProvider);
  return ListClients(repository);
});

final createClientUseCaseProvider = Provider<CreateClient>((ref) {
  final repository = ref.watch(clientsRepositoryProvider);
  return CreateClient(repository);
});

final updateClientUseCaseProvider = Provider<UpdateClient>((ref) {
  final repository = ref.watch(clientsRepositoryProvider);
  return UpdateClient(repository);
});

final deleteClientUseCaseProvider = Provider<DeleteClient>((ref) {
  final repository = ref.watch(clientsRepositoryProvider);
  return DeleteClient(repository);
});

final clientsProvider =
    FutureProvider.autoDispose<List<ClientSummary>>((ref) async {
  final auth = ref.watch(authControllerProvider);
  final orgId = auth?.orgId;
  if (auth == null || orgId == null) return const [];

  final listClients = ref.watch(listClientsUseCaseProvider);
  return listClients(
    orgId: orgId,
    simulated: SupabaseService.isSimulated,
  );
});
