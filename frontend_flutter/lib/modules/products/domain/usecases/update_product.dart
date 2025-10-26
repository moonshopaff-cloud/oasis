import 'package:oasis/modules/products/domain/entities/product_summary.dart';
import 'package:oasis/modules/products/domain/repositories/products_repository.dart';

class UpdateProduct {
  const UpdateProduct(this._repository);

  final IProductsRepository _repository;

  Future<ProductSummary> call({
    required String id,
    required ProductSummary product,
  }) {
    return _repository.update(id: id, product: product);
  }
}
