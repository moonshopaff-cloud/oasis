/// Products Module - Barrel File
/// Export public API of the Products module
/// Following Clean Architecture principles

// Domain Layer - Entities
export 'domain/entities/product_summary.dart';

// Domain Layer - UseCases
export 'domain/usecases/list_products.dart';
export 'domain/usecases/create_product.dart';
export 'domain/usecases/update_product.dart';
export 'domain/usecases/delete_product.dart';

// Presentation Layer - Providers
export 'presentation/providers/products_provider.dart';

// Dependency Injection
export 'products_injection.dart';
