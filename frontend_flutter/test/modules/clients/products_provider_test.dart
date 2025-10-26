import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:mocktail/mocktail.dart';
import 'package:oasis/modules/products/data/repositories/supabase_products_repository.dart';
import 'package:oasis/modules/products/domain/entities/product_summary.dart';
import 'package:oasis/modules/products/products_injection.dart';
import 'package:oasis/modules/shared/data/table_gateway.dart';
import 'package:oasis/providers/auth_provider.dart';
import 'package:oasis/modules/products/presentation/providers/products_provider.dart';
import 'package:oasis/services/supabase_service.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class _MockSupabaseClient extends Mock implements SupabaseClient {}

class _FakeAuthController extends AuthController {
  _FakeAuthController(AppAuth? initial) : super() {
    state = initial;
  }
}

class _FakeProductsRepository extends SupabaseProductsRepository {
  _FakeProductsRepository(this._results)
      : super(gateway: InMemoryTableGateway());

  final List<ProductSummary> _results;
  String? lastOrgId;

  @override
  Future<List<ProductSummary>> list({
    required String orgId,
    bool simulated = false,
  }) async {
    lastOrgId = orgId;
    return _results;
  }
}

void main() {
  setUp(() {
    SupabaseService.resetForTesting();
    SupabaseService.injectClient(_MockSupabaseClient(), simulated: true);
  });

  test('productsProvider delegates to repository', () async {
    final repo = _FakeProductsRepository(const [
      ProductSummary(
        id: 'p1',
        name: 'Produit',
        sku: 'SKU-1',
        type: 'service',
        priceHt: 10,
        taxRate: 20,
        active: true,
      ),
    ]);

    final container = ProviderContainer(overrides: [
      authControllerProvider.overrideWith(
        (ref) => _FakeAuthController(
          const AppAuth(
            userId: 'user',
            email: 'user@test.dev',
            emailVerified: true,
            orgId: 'tenant-products',
          ),
        ),
      ),
      productsRepositoryProvider.overrideWithValue(repo),
    ]);

    addTearDown(container.dispose);

    final products = await container.read(productsProvider.future);

    expect(products, hasLength(1));
    expect(repo.lastOrgId, 'tenant-products');
  });
}
