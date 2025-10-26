import 'package:oasis/modules/accounting/domain/entities/document_summary.dart';
import 'package:oasis/modules/accounting/domain/repositories/invoices_repository.dart';

class UpdateDocument {
  const UpdateDocument(this._repository);

  final IInvoicesRepository _repository;

  Future<DocumentSummary> call({
    required String id,
    required DocumentSummary document,
  }) {
    return _repository.update(id: id, document: document);
  }
}
