import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:oasis/modules/products/presentation/providers/products_provider.dart';

/// Formulaire d'ajustement d'inventaire
class InventoryAdjustmentsPage extends HookConsumerWidget {
  const InventoryAdjustmentsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final productsAsync = ref.watch(productsProvider);
    final selectedProduct = useState<dynamic>(null);
    final adjustmentType = useState<AdjustmentType>(AdjustmentType.add);
    final quantityController = useTextEditingController();
    final reasonController = useTextEditingController();
    final searchQuery = useState('');

    void submitAdjustment() {
      if (selectedProduct.value == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Veuillez sélectionner un produit')),
        );
        return;
      }

      if (quantityController.text.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Veuillez saisir une quantité')),
        );
        return;
      }

      // Ici on enregistrerait l'ajustement dans la base de données
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          icon: const Icon(Icons.check_circle, color: Colors.green, size: 64),
          title: const Text('Ajustement enregistré'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Produit: ${selectedProduct.value?.name}'),
              Text(
                  'Type: ${adjustmentType.value == AdjustmentType.add ? 'Ajout' : 'Retrait'}'),
              Text('Quantité: ${quantityController.text}'),
              if (reasonController.text.isNotEmpty)
                Text('Motif: ${reasonController.text}'),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                // Réinitialiser le formulaire
                selectedProduct.value = null;
                quantityController.clear();
                reasonController.clear();
              },
              child: const Text('Nouvel ajustement'),
            ),
            FilledButton(
              onPressed: () {
                Navigator.pop(context);
                Navigator.pop(context); // Retour au dashboard
              },
              child: const Text('Fermer'),
            ),
          ],
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Ajustement d\'inventaire'),
      ),
      body: productsAsync.when(
        data: (products) {
          return ListView(
            padding: const EdgeInsets.all(24),
            children: [
              Card(
                elevation: 0,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Sélectionner un produit',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 16),

                      // Recherche de produit
                      TextField(
                        decoration: InputDecoration(
                          prefixIcon: const Icon(Icons.search),
                          hintText: 'Rechercher un produit...',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        onChanged: (value) => searchQuery.value = value,
                      ),
                      const SizedBox(height: 16),

                      // Liste des produits filtrée
                      if (searchQuery.value.isNotEmpty) ...[
                        Container(
                          constraints: const BoxConstraints(maxHeight: 200),
                          decoration: BoxDecoration(
                            border: Border.all(
                              color:
                                  Theme.of(context).colorScheme.outlineVariant,
                            ),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: ListView(
                            shrinkWrap: true,
                            children: products
                                .where((product) {
                                  final query = searchQuery.value.toLowerCase();
                                  return product.name
                                          .toLowerCase()
                                          .contains(query) ||
                                      product.sku.toLowerCase().contains(query);
                                })
                                .take(5)
                                .map(
                                  (product) => ListTile(
                                    title: Text(product.name),
                                    subtitle: Text('SKU: ${product.sku}'),
                                    trailing: Text(
                                      '${product.stockQuantity?.toDouble() ?? 0} unités',
                                      style:
                                          Theme.of(context).textTheme.bodySmall,
                                    ),
                                    onTap: () {
                                      selectedProduct.value = product;
                                      searchQuery.value = '';
                                    },
                                  ),
                                )
                                .toList(),
                          ),
                        ),
                      ],

                      // Produit sélectionné
                      if (selectedProduct.value != null) ...[
                        const SizedBox(height: 16),
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color:
                                Theme.of(context).colorScheme.primaryContainer,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      selectedProduct.value!.name,
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleMedium
                                          ?.copyWith(
                                            color: Theme.of(context)
                                                .colorScheme
                                                .onPrimaryContainer,
                                          ),
                                    ),
                                    Text(
                                      'Stock actuel: ${selectedProduct.value!.stockQuantity?.toDouble() ?? 0} unités',
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodySmall
                                          ?.copyWith(
                                            color: Theme.of(context)
                                                .colorScheme
                                                .onPrimaryContainer,
                                          ),
                                    ),
                                  ],
                                ),
                              ),
                              IconButton(
                                icon: const Icon(Icons.close),
                                onPressed: () => selectedProduct.value = null,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Formulaire d'ajustement
              if (selectedProduct.value != null)
                Card(
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Détails de l\'ajustement',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 16),

                        // Type d'ajustement
                        SegmentedButton<AdjustmentType>(
                          segments: const [
                            ButtonSegment(
                              value: AdjustmentType.add,
                              label: Text('Ajouter'),
                              icon: Icon(Icons.add),
                            ),
                            ButtonSegment(
                              value: AdjustmentType.remove,
                              label: Text('Retirer'),
                              icon: Icon(Icons.remove),
                            ),
                          ],
                          selected: {adjustmentType.value},
                          onSelectionChanged:
                              (Set<AdjustmentType> newSelection) {
                            adjustmentType.value = newSelection.first;
                          },
                        ),
                        const SizedBox(height: 16),

                        // Quantité
                        TextField(
                          controller: quantityController,
                          decoration: InputDecoration(
                            labelText: 'Quantité',
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            suffixText: 'unités',
                          ),
                          keyboardType: TextInputType.number,
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                          ],
                        ),
                        const SizedBox(height: 16),

                        // Motif
                        TextField(
                          controller: reasonController,
                          decoration: InputDecoration(
                            labelText: 'Motif (optionnel)',
                            hintText:
                                'Ex: Inventaire physique, perte, casse...',
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          maxLines: 3,
                        ),
                        const SizedBox(height: 24),

                        // Bouton de validation
                        SizedBox(
                          width: double.infinity,
                          height: 56,
                          child: FilledButton.icon(
                            onPressed: submitAdjustment,
                            icon: const Icon(Icons.check),
                            label: const Text('Valider l\'ajustement'),
                          ),
                        ),
                      ],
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
    );
  }
}

enum AdjustmentType {
  add,
  remove,
}
