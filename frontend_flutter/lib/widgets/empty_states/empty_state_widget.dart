import 'package:flutter/material.dart';

class EmptyStateWidget extends StatelessWidget {
  final IconData icon;
  final String title;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  const EmptyStateWidget({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    this.actionLabel,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 64,
              color: Colors.grey[400],
            ),
            const SizedBox(height: 16),
            Text(
              title,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: Colors.grey[700],
                  ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              message,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Colors.grey[600],
                  ),
              textAlign: TextAlign.center,
            ),
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: 24),
              ElevatedButton.icon(
                onPressed: onAction,
                icon: const Icon(Icons.add),
                label: Text(actionLabel!),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class EmptyClientsState extends StatelessWidget {
  final VoidCallback? onAddClient;

  const EmptyClientsState({
    super.key,
    this.onAddClient,
  });

  @override
  Widget build(BuildContext context) {
    return EmptyStateWidget(
      icon: Icons.people_outline,
      title: 'Aucun client',
      message: 'Commencez par ajouter votre premier client',
      actionLabel: 'Ajouter un client',
      onAction: onAddClient,
    );
  }
}

class EmptyProductsState extends StatelessWidget {
  final VoidCallback? onAddProduct;

  const EmptyProductsState({
    super.key,
    this.onAddProduct,
  });

  @override
  Widget build(BuildContext context) {
    return EmptyStateWidget(
      icon: Icons.inventory_2_outlined,
      title: 'Aucun produit',
      message: 'Ajoutez des produits à votre catalogue',
      actionLabel: 'Ajouter un produit',
      onAction: onAddProduct,
    );
  }
}

class EmptyInvoicesState extends StatelessWidget {
  final VoidCallback? onAddInvoice;

  const EmptyInvoicesState({
    super.key,
    this.onAddInvoice,
  });

  @override
  Widget build(BuildContext context) {
    return EmptyStateWidget(
      icon: Icons.receipt_long_outlined,
      title: 'Aucune facture',
      message: 'Créez votre première facture',
      actionLabel: 'Créer une facture',
      onAction: onAddInvoice,
    );
  }
}

class EmptySearchState extends StatelessWidget {
  final String searchQuery;

  const EmptySearchState({
    super.key,
    required this.searchQuery,
  });

  @override
  Widget build(BuildContext context) {
    return EmptyStateWidget(
      icon: Icons.search_off,
      title: 'Aucun résultat',
      message: 'Aucun résultat trouvé pour "$searchQuery"',
    );
  }
}
