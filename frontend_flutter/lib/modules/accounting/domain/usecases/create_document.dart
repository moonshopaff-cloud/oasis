import 'package:oasis/modules/accounting/domain/entities/document_summary.dart';
import 'package:oasis/modules/accounting/domain/repositories/invoices_repository.dart';

class CreateDocument {
  const CreateDocument(this._repository);

  final IInvoicesRepository _repository;

  Future<DocumentSummary> call({
    required String orgId,
    required DocumentSummary document,
  }) {
    return _repository.create(orgId: orgId, document: document);
  }
}
