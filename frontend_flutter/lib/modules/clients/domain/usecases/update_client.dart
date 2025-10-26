import 'package:oasis/modules/clients/domain/entities/client_summary.dart';
import 'package:oasis/modules/clients/domain/repositories/clients_repository.dart';

class UpdateClient {
  const UpdateClient(this._repository);

  final IClientsRepository _repository;

  Future<ClientSummary> call({
    required String id,
    required ClientSummary client,
  }) {
    return _repository.update(id: id, client: client);
  }
}
