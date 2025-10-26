import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:oasis/providers/auth_provider.dart';
import 'package:oasis/services/supabase_service.dart';

final productsProvider =
    FutureProvider.autoDispose<List<ProductSummary>>((ref) async {
  final auth = ref.watch(authControllerProvider);
  if (auth == null) return const [];

  if (SupabaseService.isSimulated) {
    return const [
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

  final client = SupabaseService.clientOrNull;
  if (client == null || auth.orgId == null) return const [];

  final response = await client
      .from('products')
      // stock_quantity si présent sera mappé, sinon restera null
      .select('id, sku, name, type, price_ht, tax_rate, active, stock_quantity')
      .eq('org_id', auth.orgId!)
      .order('created_at', ascending: false);

  return SupabaseService.dataList(response)
      .map(ProductSummary.fromJson)
      .toList();
});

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
}
