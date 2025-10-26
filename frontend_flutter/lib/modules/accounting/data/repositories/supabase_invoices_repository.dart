import 'package:uuid/uuid.dart';

import 'package:oasis/modules/accounting/data/mappers/document_mapper.dart';
import 'package:oasis/modules/accounting/domain/entities/document_summary.dart';
import 'package:oasis/modules/accounting/domain/repositories/invoices_repository.dart';
import 'package:oasis/modules/shared/data/table_gateway.dart';

class SupabaseInvoicesRepository implements IInvoicesRepository {
  SupabaseInvoicesRepository({
    TableGateway? gateway,
    DocumentMapper? mapper,
  })  : _gateway = gateway ?? SupabaseTableGateway(),
        _mapper = mapper ?? const DocumentMapper();

  final TableGateway _gateway;
  final DocumentMapper _mapper;

  static const _table = 'documents';

  @override
  Future<List<DocumentSummary>> list({
    required String orgId,
    required String docType,
    bool simulated = false,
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
    return rows.map(_mapper.fromMap).toList();
  }

  @override
  Future<DocumentSummary> create({
    required String orgId,
    required DocumentSummary document,
  }) async {
    final payload = {
      'id': document.id.isEmpty ? const Uuid().v4() : document.id,
      'org_id': orgId,
      ..._mapper.toMap(document),
    };
    final inserted = await _gateway.insert(table: _table, values: payload);
    return _mapper.fromMap(inserted);
  }

  @override
  Future<DocumentSummary> update({
    required String id,
    required DocumentSummary document,
  }) async {
    final updated = await _gateway.update(
      table: _table,
      id: id,
      values: _mapper.toMap(document),
    );
    return _mapper.fromMap(updated);
  }

  @override
  Future<void> delete({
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
