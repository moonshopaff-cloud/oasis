/// Dependency Injection for Accounting module
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:oasis/modules/accounting/data/repositories/supabase_invoices_repository.dart';
import 'package:oasis/modules/accounting/domain/repositories/invoices_repository.dart';

final invoicesRepositoryProvider = Provider<IInvoicesRepository>((ref) {
  return SupabaseInvoicesRepository();
});
