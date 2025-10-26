import 'package:oasis/modules/accounting/domain/entities/document_summary.dart';

abstract class IInvoicesRepository {
  Future<List<DocumentSummary>> list({
    required String orgId,
    required String docType,
    bool simulated = false,
  });

  Future<DocumentSummary> create({
    required String orgId,
    required DocumentSummary document,
  });

  Future<DocumentSummary> update({
    required String id,
    required DocumentSummary document,
  });

  Future<void> delete({
    required String id,
    required String orgId,
  });
}
