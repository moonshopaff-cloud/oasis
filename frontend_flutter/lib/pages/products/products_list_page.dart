import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:oasis/modules/products/presentation/providers/products_provider.dart';
import 'package:oasis/providers/favorites_provider.dart';
import 'package:oasis/router/app_routes.dart';

class ProductsListPage extends HookConsumerWidget {
  const ProductsListPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final searchQuery = useState('');
    final productsAsync = ref.watch(productsProvider);
    final amountFormatter = useMemoized(
      () => NumberFormat.currency(locale: 'fr_FR', symbol: 'EUR '),
      const [],
    );

    Future<void> handleRefresh() async {
      ref.invalidate(productsProvider);
      await Future<void>.delayed(const Duration(milliseconds: 200));
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Catalogue'),
        actions: [
          FilledButton.icon(
            onPressed: () => context.push(AppRoutePath.productEdit),
            icon: const Icon(Icons.add),
            label: const Text('Nouveau produit'),
          ),
          const SizedBox(width: 16),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: handleRefresh,
        child: productsAsync.when(
          data: (products) {
            final filtered = products.where((product) {
              final query = searchQuery.value.toLowerCase();
              if (query.isEmpty) return true;
              return product.name.toLowerCase().contains(query) ||
                  product.sku.toLowerCase().contains(query);
            }).toList();

            return ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(16),
              children: [
                TextField(
                  decoration: InputDecoration(
                    prefixIcon: const Icon(Icons.search),
                    hintText: 'Rechercher par nom ou SKU',
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                  onChanged: (value) => searchQuery.value = value,
                ),
                const SizedBox(height: 16),
                Card(
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: DataTable(
                      columns: const [
                        DataColumn(label: Text('Nom')),
                        DataColumn(label: Text('SKU')),
                        DataColumn(label: Text('Type')),
                        DataColumn(label: Text('Prix HT')),
                        DataColumn(label: Text('Actions')),
                      ],
                      rows: filtered.map((product) {
                        final favs = ref.watch(favoritesProvider).value ??
                            const <FavoriteItem>[];
                        final isFav = favs.any((f) =>
                            f.refId == product.id && f.type == 'product');
                        return DataRow(
                          cells: [
                            DataCell(Text(product.name)),
                            DataCell(
                                Text(product.sku.isEmpty ? '-' : product.sku)),
                            DataCell(Text(product.type.toUpperCase())),
                            DataCell(Text(amountFormatter
                                .format(product.priceHt.toDouble()))),
                            DataCell(Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  tooltip: 'Modifier',
                                  onPressed: () => context.push(
                                      AppRoutePath.productEdit,
                                      extra: product.id),
                                  icon: const Icon(Icons.edit_outlined),
                                ),
                                IconButton(
                                  tooltip: isFav
                                      ? 'Retirer des favoris'
                                      : 'Ajouter aux favoris',
                                  onPressed: () => ref
                                      .read(favoritesProvider.notifier)
                                      .toggle(
                                        FavoriteItem(
                                          refId: product.id,
                                          type: 'product',
                                          label: product.name,
                                        ),
                                      ),
                                  icon: Icon(
                                      isFav ? Icons.star : Icons.star_border),
                                  color: isFav ? Colors.amber : null,
                                ),
                              ],
                            )),
                          ],
                        );
                      }).toList(),
                    ),
                  ),
                ),
              ],
            );
          },
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, _) => Center(
            child: Padding(
              padding: const EdgeInsets.all(32),
              child: Text('Impossible de charger les produits: $error'),
            ),
          ),
        ),
      ),
    );
  }
}
