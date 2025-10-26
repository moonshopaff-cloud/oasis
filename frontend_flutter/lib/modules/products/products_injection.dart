/// Dependency Injection for Products module
/// This file bridges the Data layer with the rest of the app
/// while keeping Domain and Presentation layers clean.
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:oasis/modules/products/data/repositories/supabase_products_repository.dart';
import 'package:oasis/modules/products/domain/repositories/products_repository.dart';

/// Provider for the concrete implementation of IProductsRepository
/// This is the ONLY place where we reference the Data layer implementation
final productsRepositoryProvider = Provider<IProductsRepository>((ref) {
  return SupabaseProductsRepository();
});
