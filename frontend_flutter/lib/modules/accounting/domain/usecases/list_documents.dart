import 'package:oasis/modules/accounting/domain/entities/document_summary.dart';
import 'package:oasis/modules/accounting/domain/repositories/invoices_repository.dart';

class ListDocuments {
  const ListDocuments(this._repository);

  final IInvoicesRepository _repository;

  Future<List<DocumentSummary>> call({
    required String orgId,
    required String docType,
    bool simulated = false,
  }) {
    return _repository.list(orgId: orgId, docType: docType, simulated: simulated);
  }
}
