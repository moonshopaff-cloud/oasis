import 'package:oasis/modules/products/domain/entities/product_summary.dart';

abstract class IProductsRepository {
  Future<List<ProductSummary>> list({
    required String orgId,
    bool simulated = false,
  });

  Future<ProductSummary> create({
    required String orgId,
    required ProductSummary product,
  });

  Future<ProductSummary> update({
    required String id,
    required ProductSummary product,
  });

  Future<void> delete({
    required String id,
    required String orgId,
  });
}
