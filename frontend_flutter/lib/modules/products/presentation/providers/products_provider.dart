import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:oasis/modules/products/domain/entities/product_summary.dart';
import 'package:oasis/modules/products/domain/usecases/create_product.dart';
import 'package:oasis/modules/products/domain/usecases/delete_product.dart';
import 'package:oasis/modules/products/domain/usecases/list_products.dart';
import 'package:oasis/modules/products/domain/usecases/update_product.dart';
import 'package:oasis/modules/products/products_injection.dart';
import 'package:oasis/providers/auth_provider.dart';
import 'package:oasis/services/supabase_service.dart';

final listProductsUseCaseProvider = Provider<ListProducts>((ref) {
  final repository = ref.watch(productsRepositoryProvider);
  return ListProducts(repository);
});

final createProductUseCaseProvider = Provider<CreateProduct>((ref) {
  final repository = ref.watch(productsRepositoryProvider);
  return CreateProduct(repository);
});

final updateProductUseCaseProvider = Provider<UpdateProduct>((ref) {
  final repository = ref.watch(productsRepositoryProvider);
  return UpdateProduct(repository);
});

final deleteProductUseCaseProvider = Provider<DeleteProduct>((ref) {
  final repository = ref.watch(productsRepositoryProvider);
  return DeleteProduct(repository);
});

final productsProvider =
    FutureProvider.autoDispose<List<ProductSummary>>((ref) async {
  final auth = ref.watch(authControllerProvider);
  final orgId = auth?.orgId;
  if (auth == null || orgId == null) return const [];

  final listProducts = ref.watch(listProductsUseCaseProvider);
  return listProducts(
    orgId: orgId,
    simulated: SupabaseService.isSimulated,
  );
});
