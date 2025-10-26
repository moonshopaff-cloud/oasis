import 'package:oasis/modules/products/domain/product_summary.dart';
import 'package:oasis/modules/shared/data/table_gateway.dart';
import 'package:uuid/uuid.dart';

class ProductsRepository {
  ProductsRepository({
    TableGateway? gateway,
  }) : _gateway = gateway ?? SupabaseTableGateway();

  final TableGateway _gateway;
  static const _table = 'products';

  Future<List<ProductSummary>> fetchProducts({
    required String orgId,
    required bool simulated,
  }) async {
    if (simulated) {
      return _simulatedProducts;
    }

    final rows = await _gateway.select(
      table: _table,
      orgId: orgId,
      columns: const [
        'id',
        'sku',
        'name',
        'type',
        'price_ht',
        'tax_rate',
        'active',
        'stock_quantity',
      ],
    );
    return rows.map(ProductSummary.fromJson).toList();
  }

  Future<ProductSummary> createProduct({
    required String orgId,
    required Map<String, dynamic> values,
  }) async {
    final payload = {
      'id': values['id'] ?? const Uuid().v4(),
      'org_id': orgId,
      ...values,
    };
    final inserted = await _gateway.insert(table: _table, values: payload);
    return ProductSummary.fromJson(inserted);
  }

  Future<ProductSummary> updateProduct({
    required String id,
    required Map<String, dynamic> values,
  }) async {
    final updated = await _gateway.update(
      table: _table,
      id: id,
      values: values,
    );
    return ProductSummary.fromJson(updated);
  }

  Future<void> deleteProduct({
    required String id,
    required String orgId,
  }) {
    return _gateway.delete(table: _table, id: id, orgId: orgId);
  }

  static const List<ProductSummary> _simulatedProducts = [
    ProductSummary(
      id: 'prod-1',
      name: 'Service mensuel',
      sku: 'SKU-001',
      type: 'service',
      priceHt: 99,
      taxRate: 20,
      active: true,
      stockQuantity: 25,
    ),
  ];
}
