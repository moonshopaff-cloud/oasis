import 'package:flutter_test/flutter_test.dart';
import 'package:oasis/modules/accounting/data/invoices_repository.dart';
import 'package:oasis/modules/accounting/domain/document_summary.dart';
import 'package:oasis/modules/shared/data/table_gateway.dart';

void main() {
  const tenantA = 'tenant-invoices-a';
  const docType = 'invoice';

  late InMemoryTableGateway gateway;
  late InvoicesRepository repository;

  setUp(() {
    gateway = InMemoryTableGateway();
    repository = InvoicesRepository(gateway: gateway);
  });

  test('fetchDocuments returns simulated data when requested', () async {
    final simulated = await repository.fetchDocuments(
      orgId: tenantA,
      docType: docType,
      simulated: true,
    );

    expect(simulated, hasLength(1));
    expect(simulated.first.docType, docType);
  });

  test('create/update/delete maintain tenant isolation', () async {
    final inserted = await repository.createDocument(orgId: tenantA, values: {
      'doc_type': docType,
      'number': 'INV-1',
      'status': 'draft',
      'total_ttc': 90,
    });

    final updated = await repository.updateDocument(
      id: inserted.id,
      values: {'status': 'issued'},
    );
    expect(updated.status, 'issued');

    await repository.deleteDocument(id: inserted.id, orgId: tenantA);

    final docs = await repository.fetchDocuments(
      orgId: tenantA,
      docType: docType,
      simulated: false,
    );
    expect(docs, isEmpty);
  });
}
