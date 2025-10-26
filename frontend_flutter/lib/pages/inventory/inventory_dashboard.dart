import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:oasis/router/app_routes.dart';

/// Dashboard de l'inventaire avec vue d'ensemble des stocks
class InventoryDashboardPage extends HookConsumerWidget {
  const InventoryDashboardPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final amountFormatter = useMemoized(
      () => NumberFormat.currency(locale: 'fr_FR', symbol: 'EUR '),
      const [],
    );

    // Données simulées - à remplacer par de vraies données
    final totalProducts = 156;
    final lowStockItems = 12;
    final outOfStockItems = 3;
    final totalValue = 45678.90;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Gestion des stocks'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_circle_outline),
            onPressed: () => context.push(AppRoutePath.inventoryAdjustments),
            tooltip: 'Ajustement d\'inventaire',
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          await Future<void>.delayed(const Duration(milliseconds: 200));
        },
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            // KPIs
            _KpiGrid(
              cards: [
                _KpiData(
                  title: 'Articles en stock',
                  value: totalProducts.toString(),
                  icon: Icons.inventory_2_outlined,
                  color: Colors.blue,
                ),
                _KpiData(
                  title: 'Stock faible',
                  value: lowStockItems.toString(),
                  icon: Icons.warning_outlined,
                  color: Colors.orange,
                ),
                _KpiData(
                  title: 'Rupture de stock',
                  value: outOfStockItems.toString(),
                  icon: Icons.error_outline,
                  color: Colors.red,
                ),
                _KpiData(
                  title: 'Valeur totale',
                  value: amountFormatter.format(totalValue),
                  icon: Icons.euro_outlined,
                  color: Colors.green,
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Actions rapides
            Card(
              elevation: 0,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Actions rapides',
                        style: Theme.of(context).textTheme.titleMedium),
                    const SizedBox(height: 16),
                    Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      children: [
                        _ActionButton(
                          label: 'Voir tous les stocks',
                          icon: Icons.list_alt,
                          onPressed: () =>
                              context.push(AppRoutePath.inventoryList),
                        ),
                        _ActionButton(
                          label: 'Mouvements',
                          icon: Icons.swap_horiz,
                          onPressed: () =>
                              context.push(AppRoutePath.inventoryMovements),
                        ),
                        _ActionButton(
                          label: 'Ajustement',
                          icon: Icons.tune,
                          onPressed: () =>
                              context.push(AppRoutePath.inventoryAdjustments),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Alertes de stock
            Card(
              elevation: 0,
              color: Theme.of(context).colorScheme.errorContainer,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.warning_amber_rounded,
                            color:
                                Theme.of(context).colorScheme.onErrorContainer),
                        const SizedBox(width: 8),
                        Text('Alertes de stock',
                            style: Theme.of(context)
                                .textTheme
                                .titleMedium
                                ?.copyWith(
                                  color: Theme.of(context)
                                      .colorScheme
                                      .onErrorContainer,
                                )),
                      ],
                    ),
                    const SizedBox(height: 16),
                    _AlertItem(
                      product: 'Produit A',
                      message: 'Rupture de stock',
                      severity: 'critical',
                    ),
                    const Divider(height: 24),
                    _AlertItem(
                      product: 'Produit B',
                      message: 'Stock faible (5 restants)',
                      severity: 'warning',
                    ),
                    const Divider(height: 24),
                    _AlertItem(
                      product: 'Produit C',
                      message: 'Stock faible (8 restants)',
                      severity: 'warning',
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Derniers mouvements
            Card(
              elevation: 0,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Derniers mouvements',
                            style: Theme.of(context).textTheme.titleMedium),
                        TextButton(
                          onPressed: () =>
                              context.push(AppRoutePath.inventoryMovements),
                          child: const Text('Voir tout'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    _MovementItem(
                      product: 'Produit A',
                      type: 'Entrée',
                      quantity: 50,
                      date: DateTime.now().subtract(const Duration(hours: 2)),
                    ),
                    const Divider(height: 24),
                    _MovementItem(
                      product: 'Produit B',
                      type: 'Sortie',
                      quantity: -10,
                      date: DateTime.now().subtract(const Duration(hours: 5)),
                    ),
                    const Divider(height: 24),
                    _MovementItem(
                      product: 'Produit C',
                      type: 'Ajustement',
                      quantity: 5,
                      date: DateTime.now().subtract(const Duration(days: 1)),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _KpiData {
  const _KpiData({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
  });

  final String title;
  final String value;
  final IconData icon;
  final Color color;
}

class _KpiGrid extends StatelessWidget {
  const _KpiGrid({required this.cards});

  final List<_KpiData> cards;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= 960;
        final crossAxisCount =
            isWide ? 4 : (constraints.maxWidth >= 600 ? 2 : 1);

        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: crossAxisCount,
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
            childAspectRatio: 2,
          ),
          itemCount: cards.length,
          itemBuilder: (context, index) {
            final card = cards[index];
            return Card(
              elevation: 0,
              color: card.color.withValues(alpha: 0.1),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Row(
                      children: [
                        Icon(card.icon, color: card.color),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            card.title,
                            style: Theme.of(context).textTheme.titleSmall,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      card.value,
                      style:
                          Theme.of(context).textTheme.headlineMedium?.copyWith(
                                color: card.color,
                                fontWeight: FontWeight.bold,
                              ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}

class _ActionButton extends StatelessWidget {
  const _ActionButton({
    required this.label,
    required this.icon,
    required this.onPressed,
  });

  final String label;
  final IconData icon;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton.icon(
      onPressed: onPressed,
      icon: Icon(icon),
      label: Text(label),
      style: OutlinedButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      ),
    );
  }
}

class _AlertItem extends StatelessWidget {
  const _AlertItem({
    required this.product,
    required this.message,
    required this.severity,
  });

  final String product;
  final String message;
  final String severity;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(
          severity == 'critical' ? Icons.error : Icons.warning,
          color: severity == 'critical' ? Colors.red : Colors.orange,
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                product,
                style: Theme.of(context).textTheme.titleSmall,
              ),
              Text(
                message,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _MovementItem extends StatelessWidget {
  const _MovementItem({
    required this.product,
    required this.type,
    required this.quantity,
    required this.date,
  });

  final String product;
  final String type;
  final int quantity;
  final DateTime date;

  @override
  Widget build(BuildContext context) {
    final dateFormatter = DateFormat('dd/MM/yyyy HH:mm');
    final color = quantity > 0 ? Colors.green : Colors.red;

    return Row(
      children: [
        CircleAvatar(
          backgroundColor: color.withValues(alpha: 0.1),
          child: Icon(
            quantity > 0 ? Icons.add : Icons.remove,
            color: color,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                product,
                style: Theme.of(context).textTheme.titleSmall,
              ),
              Text(
                '$type - ${dateFormatter.format(date)}',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
        ),
        Text(
          '${quantity > 0 ? '+' : ''}$quantity',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: color,
                fontWeight: FontWeight.bold,
              ),
        ),
      ],
    );
  }
}
