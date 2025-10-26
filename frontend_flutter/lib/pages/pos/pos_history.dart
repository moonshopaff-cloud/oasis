import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:intl/intl.dart';

/// Historique des ventes POS
class PosHistoryPage extends HookConsumerWidget {
  const PosHistoryPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedDateRange = useState<DateTimeRange?>(null);
    final searchQuery = useState('');
    final amountFormatter = useMemoized(
      () => NumberFormat.currency(locale: 'fr_FR', symbol: 'EUR '),
      const [],
    );
    final dateFormatter = useMemoized(
      () => DateFormat('dd/MM/yyyy HH:mm'),
      const [],
    );

    // Données simulées - à remplacer par de vraies données depuis la DB
    final sales = [
      _SaleData(
        id: '1',
        date: DateTime.now().subtract(const Duration(hours: 2)),
        amount: 45.50,
        paymentMethod: 'Carte',
        items: 3,
      ),
      _SaleData(
        id: '2',
        date: DateTime.now().subtract(const Duration(hours: 3)),
        amount: 23.80,
        paymentMethod: 'Espèces',
        items: 2,
      ),
      _SaleData(
        id: '3',
        date: DateTime.now().subtract(const Duration(hours: 5)),
        amount: 67.20,
        paymentMethod: 'Carte',
        items: 5,
      ),
      _SaleData(
        id: '4',
        date: DateTime.now().subtract(const Duration(days: 1, hours: 2)),
        amount: 156.90,
        paymentMethod: 'Carte',
        items: 8,
      ),
      _SaleData(
        id: '5',
        date: DateTime.now().subtract(const Duration(days: 1, hours: 4)),
        amount: 34.50,
        paymentMethod: 'Espèces',
        items: 2,
      ),
    ];

    final filteredSales = sales.where((sale) {
      final range = selectedDateRange.value;
      if (range != null) {
        if (sale.date.isBefore(range.start) ||
            sale.date.isAfter(range.end.add(const Duration(days: 1)))) {
          return false;
        }
      }
      return true;
    }).toList();

    final totalAmount = filteredSales.fold<double>(
      0,
      (sum, sale) => sum + sale.amount,
    );

    Future<void> selectDateRange() async {
      final picked = await showDateRangePicker(
        context: context,
        firstDate: DateTime.now().subtract(const Duration(days: 365)),
        lastDate: DateTime.now(),
        initialDateRange: selectedDateRange.value,
      );
      if (picked != null) {
        selectedDateRange.value = picked;
      }
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Historique des ventes'),
        actions: [
          if (selectedDateRange.value != null)
            TextButton.icon(
              onPressed: () => selectedDateRange.value = null,
              icon: const Icon(Icons.clear),
              label: const Text('Réinitialiser'),
            ),
          IconButton(
            icon: const Icon(Icons.calendar_today),
            onPressed: selectDateRange,
            tooltip: 'Filtrer par période',
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Column(
        children: [
          // Statistiques
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.primaryContainer,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _StatCard(
                  title: 'Total des ventes',
                  value: amountFormatter.format(totalAmount),
                  icon: Icons.euro_outlined,
                ),
                _StatCard(
                  title: 'Nombre de transactions',
                  value: filteredSales.length.toString(),
                  icon: Icons.receipt_outlined,
                ),
                _StatCard(
                  title: 'Ticket moyen',
                  value: filteredSales.isEmpty
                      ? '0€'
                      : amountFormatter
                          .format(totalAmount / filteredSales.length),
                  icon: Icons.analytics_outlined,
                ),
              ],
            ),
          ),

          // Barre de recherche et filtre de date
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    decoration: InputDecoration(
                      prefixIcon: const Icon(Icons.search),
                      hintText: 'Rechercher...',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onChanged: (value) => searchQuery.value = value,
                  ),
                ),
                if (selectedDateRange.value != null) ...[
                  const SizedBox(width: 16),
                  Chip(
                    avatar: const Icon(Icons.calendar_today, size: 18),
                    label: Text(
                      '${DateFormat('dd/MM').format(selectedDateRange.value!.start)} - ${DateFormat('dd/MM').format(selectedDateRange.value!.end)}',
                    ),
                    onDeleted: () => selectedDateRange.value = null,
                  ),
                ],
              ],
            ),
          ),

          // Liste des ventes
          Expanded(
            child: filteredSales.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.receipt_long_outlined,
                          size: 64,
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'Aucune vente',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Les ventes apparaîtront ici',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: filteredSales.length,
                    itemBuilder: (context, index) {
                      final sale = filteredSales[index];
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
                                Theme.of(context).colorScheme.primaryContainer,
                            child: Icon(
                              sale.paymentMethod == 'Carte'
                                  ? Icons.credit_card
                                  : Icons.payments,
                              color: Theme.of(context)
                                  .colorScheme
                                  .onPrimaryContainer,
                            ),
                          ),
                          title: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                amountFormatter.format(sale.amount),
                                style: Theme.of(context)
                                    .textTheme
                                    .titleLarge
                                    ?.copyWith(
                                      fontWeight: FontWeight.bold,
                                    ),
                              ),
                              Chip(
                                label: Text(sale.paymentMethod),
                                backgroundColor: Theme.of(context)
                                    .colorScheme
                                    .secondaryContainer,
                                labelStyle: TextStyle(
                                  color: Theme.of(context)
                                      .colorScheme
                                      .onSecondaryContainer,
                                ),
                              ),
                            ],
                          ),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const SizedBox(height: 8),
                              Row(
                                children: [
                                  Icon(
                                    Icons.access_time,
                                    size: 16,
                                    color: Theme.of(context)
                                        .colorScheme
                                        .onSurfaceVariant,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(dateFormatter.format(sale.date)),
                                  const SizedBox(width: 16),
                                  Icon(
                                    Icons.shopping_bag_outlined,
                                    size: 16,
                                    color: Theme.of(context)
                                        .colorScheme
                                        .onSurfaceVariant,
                                  ),
                                  const SizedBox(width: 4),
                                  Text('${sale.items} articles'),
                                ],
                              ),
                            ],
                          ),
                          trailing: IconButton(
                            icon: const Icon(Icons.more_vert),
                            onPressed: () {
                              // Afficher les détails de la vente
                              showDialog(
                                context: context,
                                builder: (context) => AlertDialog(
                                  title: const Text('Détails de la vente'),
                                  content: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text('ID: ${sale.id}'),
                                      Text(
                                          'Date: ${dateFormatter.format(sale.date)}'),
                                      Text(
                                          'Montant: ${amountFormatter.format(sale.amount)}'),
                                      Text('Paiement: ${sale.paymentMethod}'),
                                      Text('Articles: ${sale.items}'),
                                    ],
                                  ),
                                  actions: [
                                    TextButton(
                                      onPressed: () => Navigator.pop(context),
                                      child: const Text('Fermer'),
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

class _SaleData {
  const _SaleData({
    required this.id,
    required this.date,
    required this.amount,
    required this.paymentMethod,
    required this.items,
  });

  final String id;
  final DateTime date;
  final double amount;
  final String paymentMethod;
  final int items;
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.title,
    required this.value,
    required this.icon,
  });

  final String title;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icon, size: 32),
        const SizedBox(height: 8),
        Text(
          value,
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
        Text(
          title,
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    );
  }
}
