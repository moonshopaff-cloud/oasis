import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:intl/intl.dart';

class ExpensesCategoriesPage extends HookConsumerWidget {
  const ExpensesCategoriesPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final amountFormatter = NumberFormat.currency(locale: 'fr_FR', symbol: '€');

    return Scaffold(
      appBar: AppBar(title: const Text('Catégories de dépenses')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {},
        icon: const Icon(Icons.add),
        label: const Text('Nouvelle catégorie'),
      ),
      body: GridView.builder(
        padding: const EdgeInsets.all(16),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 3,
          childAspectRatio: 1.2,
          crossAxisSpacing: 16,
          mainAxisSpacing: 16,
        ),
        itemCount: _categories.length,
        itemBuilder: (context, index) {
          final category = _categories[index];
          return Card(
            child: InkWell(
              onTap: () {},
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircleAvatar(
                      radius: 30,
                      backgroundColor: category.color.withValues(alpha: 0.2),
                      child:
                          Icon(category.icon, color: category.color, size: 32),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      category.name,
                      style: Theme.of(context).textTheme.titleMedium,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      amountFormatter.format(category.total),
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                            color: Colors.red,
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${category.count} dépenses',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    const SizedBox(height: 8),
                    LinearProgressIndicator(
                      value: category.percentage / 100,
                      backgroundColor: category.color.withValues(alpha: 0.2),
                      valueColor: AlwaysStoppedAnimation<Color>(category.color),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${category.percentage}% du total',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _CategoryData {
  final String name;
  final IconData icon;
  final Color color;
  final double total;
  final int count;
  final int percentage;

  _CategoryData({
    required this.name,
    required this.icon,
    required this.color,
    required this.total,
    required this.count,
    required this.percentage,
  });
}

final _categories = [
  _CategoryData(
    name: 'Salaires',
    icon: Icons.person,
    color: Colors.blue,
    total: 25000.00,
    count: 12,
    percentage: 55,
  ),
  _CategoryData(
    name: 'Loyer',
    icon: Icons.home,
    color: Colors.green,
    total: 8000.00,
    count: 1,
    percentage: 18,
  ),
  _CategoryData(
    name: 'Fournitures',
    icon: Icons.inventory,
    color: Colors.orange,
    total: 5500.00,
    count: 45,
    percentage: 12,
  ),
  _CategoryData(
    name: 'Marketing',
    icon: Icons.campaign,
    color: Colors.purple,
    total: 3820.00,
    count: 8,
    percentage: 8,
  ),
  _CategoryData(
    name: 'Transport',
    icon: Icons.local_shipping,
    color: Colors.teal,
    total: 2000.00,
    count: 15,
    percentage: 4,
  ),
  _CategoryData(
    name: 'Informatique',
    icon: Icons.computer,
    color: Colors.indigo,
    total: 1500.00,
    count: 6,
    percentage: 3,
  ),
  _CategoryData(
    name: 'Assurances',
    icon: Icons.security,
    color: Colors.cyan,
    total: 1200.00,
    count: 2,
    percentage: 3,
  ),
  _CategoryData(
    name: 'Énergie',
    icon: Icons.bolt,
    color: Colors.amber,
    total: 980.00,
    count: 3,
    percentage: 2,
  ),
  _CategoryData(
    name: 'Télécom',
    icon: Icons.phone,
    color: Colors.lightBlue,
    total: 750.00,
    count: 4,
    percentage: 2,
  ),
  _CategoryData(
    name: 'Formation',
    icon: Icons.school,
    color: Colors.deepPurple,
    total: 600.00,
    count: 3,
    percentage: 1,
  ),
  _CategoryData(
    name: 'Entretien',
    icon: Icons.build,
    color: Colors.brown,
    total: 450.00,
    count: 7,
    percentage: 1,
  ),
  _CategoryData(
    name: 'Autres',
    icon: Icons.more_horiz,
    color: Colors.grey,
    total: 520.50,
    count: 26,
    percentage: 1,
  ),
];
