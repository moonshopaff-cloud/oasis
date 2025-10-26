import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:mocktail/mocktail.dart';
import 'package:oasis/modules/accounting/data/repositories/supabase_invoices_repository.dart';
import 'package:oasis/modules/accounting/domain/entities/document_summary.dart';
import 'package:oasis/modules/shared/data/table_gateway.dart';
import 'package:oasis/providers/auth_provider.dart';
import 'package:oasis/providers/documents_provider.dart';
import 'package:oasis/services/supabase_service.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class _MockSupabaseClient extends Mock implements SupabaseClient {}

class _FakeAuthController extends AuthController {
  _FakeAuthController(AppAuth? initial) : super() {
    state = initial;
  }
}

class _FakeInvoicesRepository extends SupabaseInvoicesRepository {
  _FakeInvoicesRepository(this._results)
      : super(gateway: InMemoryTableGateway());

  final List<DocumentSummary> _results;
  String? lastDocType;

  @override
  Future<List<DocumentSummary>> list({
    required String orgId,
    required String docType,
    bool simulated = false,
  }) async {
    lastDocType = docType;
    return _results;
  }
}

void main() {
  setUp(() {
    SupabaseService.resetForTesting();
    SupabaseService.injectClient(_MockSupabaseClient(), simulated: true);
  });

  test('documentsProvider requests documents by type', () async {
    final repo = _FakeInvoicesRepository([
      DocumentSummary(
        id: 'inv-1',
        number: 'INV-1',
        docType: 'invoice',
        status: 'issued',
        totalTtc: 100,
        issuedAt: DateTime(2025, 1, 1),
        dueAt: DateTime(2025, 1, 30),
      ),
    ]);

    final container = ProviderContainer(overrides: [
      authControllerProvider.overrideWith(
        (ref) => _FakeAuthController(
          const AppAuth(
            userId: 'user',
            email: 'user@test.dev',
            emailVerified: true,
            orgId: 'tenant-invoice',
          ),
        ),
      ),
      invoicesRepositoryProvider.overrideWithValue(repo),
    ]);

    addTearDown(container.dispose);

    final invoices = await container
        .read(documentsProvider(DocumentTypeFilter.invoice).future);

    expect(invoices, hasLength(1));
    expect(repo.lastDocType, 'invoice');
  });
}
