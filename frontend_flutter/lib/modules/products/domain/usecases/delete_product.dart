import 'package:oasis/modules/products/domain/repositories/products_repository.dart';

class DeleteProduct {
  const DeleteProduct(this._repository);

  final IProductsRepository _repository;

  Future<void> call({
    required String id,
    required String orgId,
  }) {
    return _repository.delete(id: id, orgId: orgId);
  }
}
