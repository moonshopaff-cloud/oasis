import 'package:oasis/modules/clients/domain/entities/client_summary.dart';
import 'package:oasis/modules/clients/domain/repositories/clients_repository.dart';

class CreateClient {
  const CreateClient(this._repository);

  final IClientsRepository _repository;

  Future<ClientSummary> call({
    required String orgId,
    required ClientSummary client,
  }) {
    return _repository.create(orgId: orgId, client: client);
  }
}
