import 'package:oasis/modules/clients/domain/repositories/clients_repository.dart';

class DeleteClient {
  const DeleteClient(this._repository);

  final IClientsRepository _repository;

  Future<void> call({
    required String id,
    required String orgId,
  }) {
    return _repository.delete(id: id, orgId: orgId);
  }
}
