import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:oasis/modules/accounting/data/invoices_repository.dart';
import 'package:oasis/modules/accounting/domain/document_summary.dart';
import 'package:oasis/providers/auth_provider.dart';
import 'package:oasis/services/supabase_service.dart';

enum DocumentTypeFilter { quote, order, invoice }

final invoicesRepositoryProvider = Provider<InvoicesRepository>((ref) {
  return InvoicesRepository();
});

final documentsProvider = FutureProvider.family
    .autoDispose<List<DocumentSummary>, DocumentTypeFilter>((ref, type) async {
  final auth = ref.watch(authControllerProvider);
  if (auth == null) return const [];

  if (auth.orgId == null) return const [];

  final repository = ref.watch(invoicesRepositoryProvider);
  return repository.fetchDocuments(
    orgId: auth.orgId!,
    docType: type.name,
    simulated: SupabaseService.isSimulated,
  );
});
