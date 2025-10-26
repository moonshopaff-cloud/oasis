import 'package:oasis/modules/products/domain/entities/product_summary.dart';
import 'package:oasis/modules/products/domain/repositories/products_repository.dart';

class CreateProduct {
  const CreateProduct(this._repository);

  final IProductsRepository _repository;

  Future<ProductSummary> call({
    required String orgId,
    required ProductSummary product,
  }) {
    return _repository.create(orgId: orgId, product: product);
  }
}
