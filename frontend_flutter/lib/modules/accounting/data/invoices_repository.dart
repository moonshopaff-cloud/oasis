import 'package:oasis/modules/accounting/domain/document_summary.dart';
import 'package:oasis/modules/shared/data/table_gateway.dart';
import 'package:uuid/uuid.dart';

class InvoicesRepository {
  InvoicesRepository({TableGateway? gateway})
      : _gateway = gateway ?? SupabaseTableGateway();

  final TableGateway _gateway;
  static const _table = 'documents';

  Future<List<DocumentSummary>> fetchDocuments({
    required String orgId,
    required String docType,
    required bool simulated,
  }) async {
    if (simulated) {
      return _simulatedDocuments(docType);
    }

    final rows = await _gateway.select(
      table: _table,
      orgId: orgId,
      columns: const [
        'id',
        'doc_type',
        'number',
        'status',
        'total_ttc',
        'issued_at',
        'due_at',
      ],
      filters: {'doc_type': docType},
    );
    return rows.map(DocumentSummary.fromJson).toList();
  }

  Future<DocumentSummary> createDocument({
    required String orgId,
    required Map<String, dynamic> values,
  }) async {
    final payload = {
      'id': values['id'] ?? const Uuid().v4(),
      'org_id': orgId,
      ...values,
    };
    final inserted = await _gateway.insert(table: _table, values: payload);
    return DocumentSummary.fromJson(inserted);
  }

  Future<DocumentSummary> updateDocument({
    required String id,
    required Map<String, dynamic> values,
  }) async {
    final updated = await _gateway.update(
      table: _table,
      id: id,
      values: values,
    );
    return DocumentSummary.fromJson(updated);
  }

  Future<void> deleteDocument({
    required String id,
    required String orgId,
  }) {
    return _gateway.delete(table: _table, id: id, orgId: orgId);
  }

  static List<DocumentSummary> _simulatedDocuments(String docType) {
    return [
      DocumentSummary(
        id: '$docType-1',
        number: docType == 'invoice' ? 'CMP-2025-00001' : docType.toUpperCase(),
        docType: docType,
        status: docType == 'invoice' ? 'issued' : 'draft',
        totalTtc: 118,
        issuedAt: DateTime.now().subtract(const Duration(days: 3)),
        dueAt: DateTime.now().add(const Duration(days: 12)),
      ),
    ];
  }
}
