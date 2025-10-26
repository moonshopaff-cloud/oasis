import 'package:oasis/modules/products/domain/entities/product_summary.dart';

class ProductMapper {
  const ProductMapper();

  ProductSummary fromMap(Map<String, dynamic> json) {
    return ProductSummary(
      id: json['id'] as String,
      name: json['name'] as String? ?? '',
      sku: json['sku'] as String? ?? '',
      type: json['type'] as String? ?? 'product',
      priceHt: json['price_ht'] as num? ?? 0,
      taxRate: json['tax_rate'] as num? ?? 0,
      active: json['active'] as bool? ?? true,
      stockQuantity:
          (json['stock_quantity'] as num?) ?? (json['stock'] as num?),
    );
  }

  Map<String, dynamic> toMap(ProductSummary product) {
    return {
      'id': product.id,
      'name': product.name,
      'sku': product.sku,
      'type': product.type,
      'price_ht': product.priceHt,
      'tax_rate': product.taxRate,
      'active': product.active,
      if (product.stockQuantity != null) 'stock_quantity': product.stockQuantity,
    };
  }
}
