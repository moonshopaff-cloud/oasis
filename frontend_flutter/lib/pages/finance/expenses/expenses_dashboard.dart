import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:intl/intl.dart';

class ExpensesDashboardPage extends HookConsumerWidget {
  const ExpensesDashboardPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final amountFormatter = NumberFormat.currency(locale: 'fr_FR', symbol: '€');

    return Scaffold(
      appBar: AppBar(title: const Text('Dépenses')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {},
        icon: const Icon(Icons.add),
        label: const Text('Nouvelle dépense'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _KpiGrid(
            cards: [
              _KpiData(
                title: 'Total ce mois',
                value: amountFormatter.format(45320.50),
                icon: Icons.account_balance_wallet,
                color: Colors.red,
                subtitle: '+12% vs mois dernier',
              ),
              _KpiData(
                title: 'Dépenses récurrentes',
                value: amountFormatter.format(28500.00),
                icon: Icons.repeat,
                color: Colors.orange,
                subtitle: '63% du total',
              ),
              _KpiData(
                title: 'Dépenses ponctuelles',
                value: amountFormatter.format(16820.50),
                icon: Icons.shopping_bag,
                color: Colors.blue,
                subtitle: '37% du total',
              ),
              _KpiData(
                title: 'Nombre de dépenses',
                value: '142',
                icon: Icons.receipt_long,
                color: Colors.green,
                subtitle: 'Ce mois',
              ),
            ],
          ),
          const SizedBox(height: 24),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Répartition par catégorie',
                      style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 16),
                  _CategoryBar(
                      label: 'Salaires',
                      amount: amountFormatter.format(25000),
                      percentage: 55,
                      color: Colors.blue),
                  const SizedBox(height: 8),
                  _CategoryBar(
                      label: 'Loyer',
                      amount: amountFormatter.format(8000),
                      percentage: 18,
                      color: Colors.green),
                  const SizedBox(height: 8),
                  _CategoryBar(
                      label: 'Fournitures',
                      amount: amountFormatter.format(5500),
                      percentage: 12,
                      color: Colors.orange),
                  const SizedBox(height: 8),
                  _CategoryBar(
                      label: 'Marketing',
                      amount: amountFormatter.format(3820),
                      percentage: 8,
                      color: Colors.purple),
                  const SizedBox(height: 8),
                  _CategoryBar(
                      label: 'Autres',
                      amount: amountFormatter.format(3000),
                      percentage: 7,
                      color: Colors.grey),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Dépenses récentes',
                      style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 16),
                  ...List.generate(
                    5,
                    (index) => ListTile(
                      leading: CircleAvatar(
                        child: Icon(_iconForCategory(index)),
                      ),
                      title: Text(_expenseName(index)),
                      subtitle: Text(_categoryName(index)),
                      trailing: Text(
                        amountFormatter.format(_randomAmount(index)),
                        style: Theme.of(context)
                            .textTheme
                            .titleMedium
                            ?.copyWith(color: Colors.red),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  IconData _iconForCategory(int index) {
    final icons = [
      Icons.person,
      Icons.home,
      Icons.inventory,
      Icons.campaign,
      Icons.local_shipping
    ];
    return icons[index % icons.length];
  }

  String _expenseName(int index) {
    final names = [
      'Salaire Janvier',
      'Loyer Février',
      'Achat fournitures',
      'Campagne publicitaire',
      'Livraison marchandises'
    ];
    return names[index % names.length];
  }

  String _categoryName(int index) {
    final categories = [
      'Salaires',
      'Loyer',
      'Fournitures',
      'Marketing',
      'Transport'
    ];
    return categories[index % categories.length];
  }

  double _randomAmount(int index) {
    final amounts = [25000.00, 8000.00, 1234.50, 2500.00, 890.75];
    return amounts[index % amounts.length];
  }
}

class _KpiGrid extends StatelessWidget {
  const _KpiGrid({required this.cards});
  final List<_KpiData> cards;

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 4,
        childAspectRatio: 1.5,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
      ),
      itemCount: cards.length,
      itemBuilder: (context, index) => _KpiCard(data: cards[index]),
    );
  }
}

class _KpiCard extends StatelessWidget {
  const _KpiCard({required this.data});
  final _KpiData data;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(data.icon, color: data.color),
                const Spacer(),
              ],
            ),
            const SizedBox(height: 8),
            Text(data.value,
                style: Theme.of(context)
                    .textTheme
                    .headlineSmall
                    ?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            Text(data.title, style: Theme.of(context).textTheme.bodyMedium),
            if (data.subtitle != null) ...[
              const SizedBox(height: 4),
              Text(data.subtitle!,
                  style: Theme.of(context)
                      .textTheme
                      .bodySmall
                      ?.copyWith(color: Colors.grey)),
            ],
          ],
        ),
      ),
    );
  }
}

class _KpiData {
  final String title;
  final String value;
  final IconData icon;
  final Color color;
  final String? subtitle;

  _KpiData({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
    this.subtitle,
  });
}

class _CategoryBar extends StatelessWidget {
  const _CategoryBar({
    required this.label,
    required this.amount,
    required this.percentage,
    required this.color,
  });

  final String label;
  final String amount;
  final int percentage;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: Theme.of(context).textTheme.bodyMedium),
            Text(amount,
                style: Theme.of(context)
                    .textTheme
                    .bodyMedium
                    ?.copyWith(fontWeight: FontWeight.bold)),
          ],
        ),
        const SizedBox(height: 4),
        LinearProgressIndicator(
          value: percentage / 100,
          backgroundColor: color.withValues(alpha: 0.2),
          valueColor: AlwaysStoppedAnimation<Color>(color),
        ),
      ],
    );
  }
}
