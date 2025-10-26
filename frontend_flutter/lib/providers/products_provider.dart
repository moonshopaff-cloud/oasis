import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:oasis/modules/products/data/products_repository.dart';
import 'package:oasis/modules/products/domain/product_summary.dart';
import 'package:oasis/providers/auth_provider.dart';
import 'package:oasis/services/supabase_service.dart';

final productsRepositoryProvider = Provider<ProductsRepository>((ref) {
  return ProductsRepository();
});

final productsProvider =
    FutureProvider.autoDispose<List<ProductSummary>>((ref) async {
  final auth = ref.watch(authControllerProvider);
  if (auth == null) return const [];

  if (auth.orgId == null) return const [];

  final repository = ref.watch(productsRepositoryProvider);
  return repository.fetchProducts(
    orgId: auth.orgId!,
    simulated: SupabaseService.isSimulated,
  );
});
