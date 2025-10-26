import 'package:oasis/modules/products/domain/entities/product_summary.dart';
import 'package:oasis/modules/products/domain/repositories/products_repository.dart';

class ListProducts {
  const ListProducts(this._repository);

  final IProductsRepository _repository;

  Future<List<ProductSummary>> call({
    required String orgId,
    bool simulated = false,
  }) {
    return _repository.list(orgId: orgId, simulated: simulated);
  }
}
