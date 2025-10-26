import 'package:flutter_test/flutter_test.dart';
import 'package:oasis/modules/products/data/products_repository.dart';
import 'package:oasis/modules/shared/data/table_gateway.dart';

void main() {
  const tenant = 'tenant-products';

  late InMemoryTableGateway gateway;
  late ProductsRepository repository;

  setUp(() {
    gateway = InMemoryTableGateway();
    repository = ProductsRepository(gateway: gateway);
  });

  test('createProduct stores values with tenant isolation', () async {
    final product = await repository.createProduct(orgId: tenant, values: {
      'name': 'Produit A',
      'sku': 'SKU-1',
      'price_ht': 10,
      'tax_rate': 20,
    });

    expect(product.name, 'Produit A');

    final products = await repository.fetchProducts(
      orgId: tenant,
      simulated: false,
    );
    expect(products, hasLength(1));
  });

  test('deleteProduct removes only matching tenant rows', () async {
    final created = await repository.createProduct(orgId: tenant, values: {
      'name': 'Produit B',
      'sku': 'SKU-2',
    });

    await repository.deleteProduct(id: created.id, orgId: tenant);

    final products = await repository.fetchProducts(
      orgId: tenant,
      simulated: false,
    );
    expect(products, isEmpty);
  });
}
