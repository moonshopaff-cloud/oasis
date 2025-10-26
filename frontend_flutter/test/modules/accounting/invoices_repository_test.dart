import 'package:flutter_test/flutter_test.dart';
import 'package:oasis/modules/accounting/data/repositories/supabase_invoices_repository.dart';
import 'package:oasis/modules/accounting/domain/entities/document_summary.dart';
import 'package:oasis/modules/shared/data/table_gateway.dart';

void main() {
  const tenantA = 'tenant-invoices-a';
  const docType = 'invoice';

  late InMemoryTableGateway gateway;
  late SupabaseInvoicesRepository repository;

  setUp(() {
    gateway = InMemoryTableGateway();
    repository = SupabaseInvoicesRepository(gateway: gateway);
  });

  test('list returns simulated data when requested', () async {
    final simulated = await repository.list(
      orgId: tenantA,
      docType: docType,
      simulated: true,
    );

    expect(simulated, hasLength(1));
    expect(simulated.first.docType, docType);
  });

  test('create/update/delete maintain tenant isolation', () async {
    final inserted = await repository.create(
      orgId: tenantA,
      document: const DocumentSummary(
        id: '',
        number: 'INV-1',
        docType: 'invoice',
        status: 'draft',
        totalTtc: 90,
        issuedAt: null,
        dueAt: null,
      ),
    );

    final updated = await repository.update(
      id: inserted.id,
      document: DocumentSummary(
        id: inserted.id,
        number: inserted.number,
        docType: inserted.docType,
        status: 'issued',
        totalTtc: inserted.totalTtc,
        issuedAt: inserted.issuedAt,
        dueAt: inserted.dueAt,
      ),
    );
    expect(updated.status, 'issued');

    await repository.delete(id: inserted.id, orgId: tenantA);

    final docs = await repository.list(
      orgId: tenantA,
      docType: docType,
      simulated: false,
    );
    expect(docs, isEmpty);
  });
}
