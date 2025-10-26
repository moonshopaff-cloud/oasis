import 'package:oasis/modules/accounting/domain/entities/document_summary.dart';

class DocumentMapper {
  const DocumentMapper();

  DocumentSummary fromMap(Map<String, dynamic> json) {
    return DocumentSummary(
      id: json['id'] as String,
      number: json['number'] as String? ?? '',
      docType: json['doc_type'] as String? ?? 'quote',
      status: json['status'] as String? ?? 'draft',
      totalTtc: json['total_ttc'] as num? ?? 0,
      issuedAt: json['issued_at'] != null
          ? DateTime.tryParse(json['issued_at'] as String)
          : null,
      dueAt: json['due_at'] != null
          ? DateTime.tryParse(json['due_at'] as String)
          : null,
    );
  }

  Map<String, dynamic> toMap(DocumentSummary document) {
    return {
      'id': document.id,
      'number': document.number,
      'doc_type': document.docType,
      'status': document.status,
      'total_ttc': document.totalTtc,
      if (document.issuedAt != null) 'issued_at': document.issuedAt!.toIso8601String(),
      if (document.dueAt != null) 'due_at': document.dueAt!.toIso8601String(),
    };
  }
}
