import 'package:oasis/modules/clients/domain/entities/client_summary.dart';
import 'package:oasis/modules/clients/domain/repositories/clients_repository.dart';

class ListClients {
  const ListClients(this._repository);

  final IClientsRepository _repository;

  Future<List<ClientSummary>> call({
    required String orgId,
    bool simulated = false,
  }) {
    return _repository.list(orgId: orgId, simulated: simulated);
  }
}
