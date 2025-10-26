import 'package:uuid/uuid.dart';

import 'package:oasis/modules/products/data/mappers/product_mapper.dart';
import 'package:oasis/modules/products/domain/entities/product_summary.dart';
import 'package:oasis/modules/products/domain/repositories/products_repository.dart';
import 'package:oasis/modules/shared/data/table_gateway.dart';

class SupabaseProductsRepository implements IProductsRepository {
  SupabaseProductsRepository({
    TableGateway? gateway,
    ProductMapper? mapper,
  })  : _gateway = gateway ?? SupabaseTableGateway(),
        _mapper = mapper ?? const ProductMapper();

  final TableGateway _gateway;
  final ProductMapper _mapper;

  static const _table = 'products';

  @override
  Future<List<ProductSummary>> list({
    required String orgId,
    bool simulated = false,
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
    return rows.map(_mapper.fromMap).toList();
  }

  @override
  Future<ProductSummary> create({
    required String orgId,
    required ProductSummary product,
  }) async {
    final payload = {
      'id': product.id.isEmpty ? const Uuid().v4() : product.id,
      'org_id': orgId,
      ..._mapper.toMap(product),
    };
    final inserted = await _gateway.insert(table: _table, values: payload);
    return _mapper.fromMap(inserted);
  }

  @override
  Future<ProductSummary> update({
    required String id,
    required ProductSummary product,
  }) async {
    final updated = await _gateway.update(
      table: _table,
      id: id,
      values: _mapper.toMap(product),
    );
    return _mapper.fromMap(updated);
  }

  @override
  Future<void> delete({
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
