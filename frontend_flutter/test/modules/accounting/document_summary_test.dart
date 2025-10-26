import 'package:flutter_test/flutter_test.dart';
import 'package:oasis/modules/accounting/domain/entities/document_summary.dart';

void main() {
  test('DocumentSummary.fromJson parses ISO dates when present', () {
    final now = DateTime.now();
    final doc = DocumentSummary.fromJson({
      'id': 'inv-1',
      'number': 'INV-001',
      'doc_type': 'invoice',
      'status': 'issued',
      'total_ttc': 120,
      'issued_at': now.toIso8601String(),
      'due_at': now.add(const Duration(days: 30)).toIso8601String(),
    });

    expect(doc.docType, 'invoice');
    expect(doc.totalTtc, 120);
    expect(doc.issuedAt, isA<DateTime>());
    expect(doc.dueAt, isNotNull);

    final fallbackDoc = DocumentSummary.fromJson({'id': 'quote-1'});
    expect(fallbackDoc.docType, 'quote');
    expect(fallbackDoc.status, 'draft');
  });
}
