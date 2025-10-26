import 'package:flutter_test/flutter_test.dart';
import 'package:oasis/modules/products/domain/entities/product_summary.dart';

void main() {
  test('ProductSummary.fromJson maps optional fields safely', () {
    final product = ProductSummary.fromJson({
      'id': 'p1',
      'name': 'Produit',
      'sku': 'SKU-1',
      'price_ht': 50,
      'tax_rate': 10,
      'active': false,
    });

    expect(product.stockQuantity, isNull);
    expect(product.active, isFalse);
    expect(product.priceHt, 50);

    final productWithStock = ProductSummary.fromJson({
      'id': 'p2',
      'name': 'Produit',
      'sku': 'SKU-2',
      'stock': 7,
    });

    expect(productWithStock.stockQuantity, 7);
  });
}
