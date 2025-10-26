class ProductSummary {
  const ProductSummary({
    required this.id,
    required this.name,
    required this.sku,
    required this.type,
    required this.priceHt,
    required this.taxRate,
    required this.active,
    this.stockQuantity,
  });

  final String id;
  final String name;
  final String sku;
  final String type;
  final num priceHt;
  final num taxRate;
  final bool active;
  final num? stockQuantity;

  factory ProductSummary.fromJson(Map<String, dynamic> json) {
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

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'sku': sku,
      'type': type,
      'price_ht': priceHt,
      'tax_rate': taxRate,
      'active': active,
      if (stockQuantity != null) 'stock_quantity': stockQuantity,
    };
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ProductSummary &&
        other.id == id &&
        other.name == name &&
        other.sku == sku &&
        other.type == type &&
        other.priceHt == priceHt &&
        other.taxRate == taxRate &&
        other.active == active &&
        other.stockQuantity == stockQuantity;
  }

  @override
  int get hashCode => Object.hash(
        id,
        name,
        sku,
        type,
        priceHt,
        taxRate,
        active,
        stockQuantity,
      );
}
