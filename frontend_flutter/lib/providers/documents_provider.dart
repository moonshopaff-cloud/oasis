import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:oasis/modules/accounting/domain/entities/document_summary.dart';
import 'package:oasis/modules/accounting/presentation/providers/invoices_provider.dart';

export 'package:oasis/modules/accounting/accounting_injection.dart'
    show invoicesRepositoryProvider;
export 'package:oasis/modules/accounting/presentation/providers/invoices_provider.dart'
    show invoicesProvider;

enum DocumentTypeFilter { quote, order, invoice }

/// Legacy provider that wraps the new accounting module provider
/// Kept for backward compatibility with existing pages
final documentsProvider = FutureProvider.family
    .autoDispose<List<DocumentSummary>, DocumentTypeFilter>((ref, type) async {
  // Use the new invoicesProvider from accounting module
  return ref.watch(invoicesProvider(type.name).future);
});
