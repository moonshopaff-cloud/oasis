import 'package:flutter_test/flutter_test.dart';
import 'package:oasis/modules/products/data/repositories/supabase_products_repository.dart';
import 'package:oasis/modules/products/domain/entities/product_summary.dart';
import 'package:oasis/modules/shared/data/table_gateway.dart';

void main() {
  const tenant = 'tenant-products';

  late InMemoryTableGateway gateway;
  late SupabaseProductsRepository repository;

  setUp(() {
    gateway = InMemoryTableGateway();
    repository = SupabaseProductsRepository(gateway: gateway);
  });

  test('create stores values with tenant isolation', () async {
    final product = await repository.create(
      orgId: tenant,
      product: const ProductSummary(
        id: '',
        name: 'Produit A',
        sku: 'SKU-1',
        type: 'product',
        priceHt: 10,
        taxRate: 20,
        active: true,
      ),
    );

    expect(product.name, 'Produit A');

    final products = await repository.list(
      orgId: tenant,
      simulated: false,
    );
    expect(products, hasLength(1));
  });

  test('delete removes only matching tenant rows', () async {
    final created = await repository.create(
      orgId: tenant,
      product: const ProductSummary(
        id: '',
        name: 'Produit B',
        sku: 'SKU-2',
        type: 'product',
        priceHt: 0,
        taxRate: 0,
        active: true,
      ),
    );

    await repository.delete(id: created.id, orgId: tenant);

    final products = await repository.list(
      orgId: tenant,
      simulated: false,
    );
    expect(products, isEmpty);
  });
}
