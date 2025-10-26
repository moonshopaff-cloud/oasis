import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:oasis/modules/accounting/accounting_injection.dart';
import 'package:oasis/modules/accounting/domain/entities/document_summary.dart';
import 'package:oasis/modules/accounting/domain/usecases/create_document.dart';
import 'package:oasis/modules/accounting/domain/usecases/delete_document.dart';
import 'package:oasis/modules/accounting/domain/usecases/list_documents.dart';
import 'package:oasis/modules/accounting/domain/usecases/update_document.dart';
import 'package:oasis/providers/auth_provider.dart';
import 'package:oasis/services/supabase_service.dart';

final listDocumentsUseCaseProvider = Provider<ListDocuments>((ref) {
  final repository = ref.watch(invoicesRepositoryProvider);
  return ListDocuments(repository);
});

final createDocumentUseCaseProvider = Provider<CreateDocument>((ref) {
  final repository = ref.watch(invoicesRepositoryProvider);
  return CreateDocument(repository);
});

final updateDocumentUseCaseProvider = Provider<UpdateDocument>((ref) {
  final repository = ref.watch(invoicesRepositoryProvider);
  return UpdateDocument(repository);
});

final deleteDocumentUseCaseProvider = Provider<DeleteDocument>((ref) {
  final repository = ref.watch(invoicesRepositoryProvider);
  return DeleteDocument(repository);
});

final invoicesProvider = FutureProvider.autoDispose
    .family<List<DocumentSummary>, String>((ref, docType) async {
  final auth = ref.watch(authControllerProvider);
  final orgId = auth?.orgId;
  if (auth == null || orgId == null) return const [];

  final listDocuments = ref.watch(listDocumentsUseCaseProvider);
  return listDocuments(
    orgId: orgId,
    docType: docType,
    simulated: SupabaseService.isSimulated,
  );
});
