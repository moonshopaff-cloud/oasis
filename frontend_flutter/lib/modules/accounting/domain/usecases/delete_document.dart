import 'package:oasis/modules/accounting/domain/repositories/invoices_repository.dart';

class DeleteDocument {
  const DeleteDocument(this._repository);

  final IInvoicesRepository _repository;

  Future<void> call({
    required String id,
    required String orgId,
  }) {
    return _repository.delete(id: id, orgId: orgId);
  }
}
