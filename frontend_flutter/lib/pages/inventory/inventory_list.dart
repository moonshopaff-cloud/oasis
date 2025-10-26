import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:oasis/modules/products/presentation/providers/products_provider.dart';

/// Liste complète des stocks avec filtres et recherche
class InventoryListPage extends HookConsumerWidget {
  const InventoryListPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final productsAsync = ref.watch(productsProvider);
    final searchQuery = useState('');
    final stockFilter = useState<StockFilter>(StockFilter.all);

    Future<void> handleRefresh() async {
      ref.invalidate(productsProvider);
      await Future<void>.delayed(const Duration(milliseconds: 200));
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Liste des stocks'),
      ),
      body: RefreshIndicator(
        onRefresh: handleRefresh,
        child: Column(
          children: [
            // Barre de recherche et filtres
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surfaceContainerHighest,
              ),
              child: Column(
                children: [
                  TextField(
                    decoration: InputDecoration(
                      prefixIcon: const Icon(Icons.search),
                      hintText: 'Rechercher un produit...',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      filled: true,
                      fillColor: Theme.of(context).colorScheme.surface,
                    ),
                    onChanged: (value) => searchQuery.value = value,
                  ),
                  const SizedBox(height: 12),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        FilterChip(
                          label: const Text('Tous'),
                          selected: stockFilter.value == StockFilter.all,
                          onSelected: (selected) {
                            if (selected) stockFilter.value = StockFilter.all;
                          },
                        ),
                        const SizedBox(width: 8),
                        FilterChip(
                          label: const Text('En stock'),
                          selected: stockFilter.value == StockFilter.inStock,
                          onSelected: (selected) {
                            if (selected)
                              stockFilter.value = StockFilter.inStock;
                          },
                        ),
                        const SizedBox(width: 8),
                        FilterChip(
                          label: const Text('Stock faible'),
                          selected: stockFilter.value == StockFilter.lowStock,
                          onSelected: (selected) {
                            if (selected)
                              stockFilter.value = StockFilter.lowStock;
                          },
                        ),
                        const SizedBox(width: 8),
                        FilterChip(
                          label: const Text('Rupture'),
                          selected: stockFilter.value == StockFilter.outOfStock,
                          onSelected: (selected) {
                            if (selected)
                              stockFilter.value = StockFilter.outOfStock;
                          },
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // Liste des produits
            Expanded(
              child: productsAsync.when(
                data: (products) {
                  final filtered = products.where((product) {
                    // Filtre de recherche
                    final query = searchQuery.value.toLowerCase();
                    if (query.isNotEmpty) {
                      final matchesSearch =
                          product.name.toLowerCase().contains(query) ||
                              product.sku.toLowerCase().contains(query);
                      if (!matchesSearch) return false;
                    }

                    // Filtre de stock
                    final quantity = product.stockQuantity?.toDouble() ?? 0;
                    switch (stockFilter.value) {
                      case StockFilter.all:
                        return true;
                      case StockFilter.inStock:
                        return quantity > 10;
                      case StockFilter.lowStock:
                        return quantity > 0 && quantity <= 10;
                      case StockFilter.outOfStock:
                        return quantity == 0;
                    }
                  }).toList();

                  if (filtered.isEmpty) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.inventory_2_outlined,
                            size: 64,
                            color:
                                Theme.of(context).colorScheme.onSurfaceVariant,
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'Aucun produit trouvé',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                        ],
                      ),
                    );
                  }

                  return ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: filtered.length,
                    itemBuilder: (context, index) {
                      final product = filtered[index];
                      final quantity = product.stockQuantity?.toDouble() ?? 0;
                      final stockStatus = _getStockStatus(quantity);

                      return Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                          side: BorderSide(
                            color: Theme.of(context).colorScheme.outlineVariant,
                          ),
                        ),
                        child: ListTile(
                          contentPadding: const EdgeInsets.all(16),
                          leading: CircleAvatar(
                            backgroundColor:
                                stockStatus.color.withValues(alpha: 0.1),
                            child: Icon(
                              Icons.inventory_2_outlined,
                              color: stockStatus.color,
                            ),
                          ),
                          title: Text(
                            product.name,
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const SizedBox(height: 4),
                              if (product.sku.isNotEmpty)
                                Text('SKU: ${product.sku}'),
                              const SizedBox(height: 4),
                              Row(
                                children: [
                                  Chip(
                                    label: Text(stockStatus.label),
                                    backgroundColor: stockStatus.color
                                        .withValues(alpha: 0.1),
                                    labelStyle: TextStyle(
                                      color: stockStatus.color,
                                      fontSize: 12,
                                    ),
                                    padding: EdgeInsets.zero,
                                    materialTapTargetSize:
                                        MaterialTapTargetSize.shrinkWrap,
                                  ),
                                ],
                              ),
                            ],
                          ),
                          trailing: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                quantity.toStringAsFixed(0),
                                style: Theme.of(context)
                                    .textTheme
                                    .headlineSmall
                                    ?.copyWith(
                                      color: stockStatus.color,
                                      fontWeight: FontWeight.bold,
                                    ),
                              ),
                              Text(
                                'unités',
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  );
                },
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (error, _) => Center(
                  child: Padding(
                    padding: const EdgeInsets.all(32),
                    child: Text('Impossible de charger les stocks: $error'),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  _StockStatus _getStockStatus(double quantity) {
    if (quantity == 0) {
      return _StockStatus(
        label: 'Rupture de stock',
        color: Colors.red,
      );
    } else if (quantity <= 10) {
      return _StockStatus(
        label: 'Stock faible',
        color: Colors.orange,
      );
    } else {
      return _StockStatus(
        label: 'En stock',
        color: Colors.green,
      );
    }
  }
}

enum StockFilter {
  all,
  inStock,
  lowStock,
  outOfStock,
}

class _StockStatus {
  const _StockStatus({required this.label, required this.color});

  final String label;
  final Color color;
}
