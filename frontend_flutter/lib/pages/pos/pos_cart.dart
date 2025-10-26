import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:oasis/modules/products/presentation/providers/products_provider.dart';
import 'package:oasis/router/app_routes.dart';

/// Panier de vente POS avec scan de produits
class PosCartPage extends HookConsumerWidget {
  const PosCartPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final productsAsync = ref.watch(productsProvider);
    final searchQuery = useState('');
    final cartItems = useState<List<CartItem>>([]);
    final amountFormatter = useMemoized(
      () => NumberFormat.currency(locale: 'fr_FR', symbol: 'EUR '),
      const [],
    );

    // Calculer le total du panier
    final total = cartItems.value.fold<double>(
      0,
      (sum, item) => sum + (item.product.priceHt.toDouble() * item.quantity),
    );

    void addToCart(product) {
      final existing = cartItems.value.indexWhere(
        (item) => item.product.id == product.id,
      );

      if (existing >= 0) {
        // Incrémenter la quantité
        final updated = List<CartItem>.from(cartItems.value);
        updated[existing] = CartItem(
          product: product,
          quantity: updated[existing].quantity + 1,
        );
        cartItems.value = updated;
      } else {
        // Ajouter un nouvel article
        cartItems.value = [
          ...cartItems.value,
          CartItem(product: product, quantity: 1),
        ];
      }
    }

    void removeFromCart(int index) {
      final updated = List<CartItem>.from(cartItems.value);
      updated.removeAt(index);
      cartItems.value = updated;
    }

    void updateQuantity(int index, int newQuantity) {
      if (newQuantity <= 0) {
        removeFromCart(index);
        return;
      }

      final updated = List<CartItem>.from(cartItems.value);
      updated[index] = CartItem(
        product: updated[index].product,
        quantity: newQuantity,
      );
      cartItems.value = updated;
    }

    void clearCart() {
      cartItems.value = [];
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Nouvelle vente'),
        actions: [
          if (cartItems.value.isNotEmpty)
            TextButton.icon(
              onPressed: clearCart,
              icon: const Icon(Icons.clear_all),
              label: const Text('Vider'),
            ),
          const SizedBox(width: 8),
        ],
      ),
      body: Row(
        children: [
          // Partie gauche: Sélection des produits
          Expanded(
            flex: 3,
            child: Column(
              children: [
                // Barre de recherche
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: TextField(
                    decoration: InputDecoration(
                      prefixIcon: const Icon(Icons.search),
                      hintText:
                          'Rechercher un produit ou scanner un code-barres',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onChanged: (value) => searchQuery.value = value,
                  ),
                ),

                // Liste des produits
                Expanded(
                  child: productsAsync.when(
                    data: (products) {
                      final filtered = products.where((product) {
                        if (!product.active) return false;
                        final query = searchQuery.value.toLowerCase();
                        if (query.isEmpty) return true;
                        return product.name.toLowerCase().contains(query) ||
                            product.sku.toLowerCase().contains(query);
                      }).toList();

                      return GridView.builder(
                        padding: const EdgeInsets.all(16),
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 3,
                          childAspectRatio: 1.2,
                          crossAxisSpacing: 16,
                          mainAxisSpacing: 16,
                        ),
                        itemCount: filtered.length,
                        itemBuilder: (context, index) {
                          final product = filtered[index];
                          return Card(
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                              side: BorderSide(
                                color: Theme.of(context)
                                    .colorScheme
                                    .outlineVariant,
                              ),
                            ),
                            child: InkWell(
                              onTap: () => addToCart(product),
                              borderRadius: BorderRadius.circular(12),
                              child: Padding(
                                padding: const EdgeInsets.all(12),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      product.type == 'product'
                                          ? Icons.inventory_2_outlined
                                          : Icons.room_service_outlined,
                                      size: 40,
                                      color:
                                          Theme.of(context).colorScheme.primary,
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      product.name,
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleSmall,
                                      textAlign: TextAlign.center,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      amountFormatter
                                          .format(product.priceHt.toDouble()),
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleMedium
                                          ?.copyWith(
                                            color: Theme.of(context)
                                                .colorScheme
                                                .primary,
                                            fontWeight: FontWeight.bold,
                                          ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                      );
                    },
                    loading: () =>
                        const Center(child: CircularProgressIndicator()),
                    error: (error, _) => Center(
                      child: Padding(
                        padding: const EdgeInsets.all(32),
                        child:
                            Text('Impossible de charger les produits: $error'),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Partie droite: Panier
          Container(
            width: 400,
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surfaceContainerHighest,
              border: Border(
                left: BorderSide(
                  color: Theme.of(context).colorScheme.outlineVariant,
                ),
              ),
            ),
            child: Column(
              children: [
                // En-tête du panier
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.primaryContainer,
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.shopping_cart,
                        color: Theme.of(context).colorScheme.onPrimaryContainer,
                      ),
                      const SizedBox(width: 12),
                      Text(
                        'Panier (${cartItems.value.length})',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              color: Theme.of(context)
                                  .colorScheme
                                  .onPrimaryContainer,
                            ),
                      ),
                    ],
                  ),
                ),

                // Articles du panier
                Expanded(
                  child: cartItems.value.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.shopping_cart_outlined,
                                size: 64,
                                color: Theme.of(context)
                                    .colorScheme
                                    .onSurfaceVariant,
                              ),
                              const SizedBox(height: 16),
                              Text(
                                'Panier vide',
                                style: Theme.of(context).textTheme.titleMedium,
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'Sélectionnez des produits pour commencer',
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            ],
                          ),
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.all(16),
                          itemCount: cartItems.value.length,
                          itemBuilder: (context, index) {
                            final item = cartItems.value[index];
                            return Card(
                              margin: const EdgeInsets.only(bottom: 12),
                              child: Padding(
                                padding: const EdgeInsets.all(12),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Expanded(
                                          child: Text(
                                            item.product.name,
                                            style: Theme.of(context)
                                                .textTheme
                                                .titleSmall,
                                            maxLines: 2,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                        IconButton(
                                          icon:
                                              const Icon(Icons.delete_outline),
                                          iconSize: 20,
                                          onPressed: () =>
                                              removeFromCart(index),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 8),
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Row(
                                          children: [
                                            IconButton(
                                              icon: const Icon(Icons.remove),
                                              iconSize: 20,
                                              onPressed: () => updateQuantity(
                                                  index, item.quantity - 1),
                                            ),
                                            Text(
                                              '${item.quantity}',
                                              style: Theme.of(context)
                                                  .textTheme
                                                  .titleMedium,
                                            ),
                                            IconButton(
                                              icon: const Icon(Icons.add),
                                              iconSize: 20,
                                              onPressed: () => updateQuantity(
                                                  index, item.quantity + 1),
                                            ),
                                          ],
                                        ),
                                        Text(
                                          amountFormatter.format(
                                              item.product.priceHt.toDouble() *
                                                  item.quantity),
                                          style: Theme.of(context)
                                              .textTheme
                                              .titleMedium
                                              ?.copyWith(
                                                fontWeight: FontWeight.bold,
                                              ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                ),

                // Total et bouton payer
                if (cartItems.value.isNotEmpty)
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.surface,
                      border: Border(
                        top: BorderSide(
                          color: Theme.of(context).colorScheme.outlineVariant,
                        ),
                      ),
                    ),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Total HT',
                              style: Theme.of(context).textTheme.titleLarge,
                            ),
                            Text(
                              amountFormatter.format(total),
                              style: Theme.of(context)
                                  .textTheme
                                  .headlineMedium
                                  ?.copyWith(
                                    color:
                                        Theme.of(context).colorScheme.primary,
                                    fontWeight: FontWeight.bold,
                                  ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        SizedBox(
                          width: double.infinity,
                          height: 56,
                          child: FilledButton.icon(
                            onPressed: () {
                              context.push(
                                AppRoutePath.posCheckout,
                                extra: {
                                  'items': cartItems.value,
                                  'total': total,
                                },
                              );
                            },
                            icon: const Icon(Icons.payment),
                            label: const Text('Passer au paiement'),
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class CartItem {
  const CartItem({required this.product, required this.quantity});

  final dynamic product; // ProductModel
  final int quantity;
}
