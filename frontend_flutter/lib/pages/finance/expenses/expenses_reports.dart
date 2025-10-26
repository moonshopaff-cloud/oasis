import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:intl/intl.dart';

enum ExpenseReportType { monthly, yearly, category, supplier }

class ExpensesReportsPage extends HookConsumerWidget {
  const ExpensesReportsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final amountFormatter = NumberFormat.currency(locale: 'fr_FR', symbol: '€');
    final selectedReport = useState(ExpenseReportType.monthly);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Rapports de dépenses'),
        actions: [
          IconButton(
            icon: const Icon(Icons.download),
            onPressed: () {},
            tooltip: 'Exporter',
          ),
          IconButton(
            icon: const Icon(Icons.print),
            onPressed: () {},
            tooltip: 'Imprimer',
          ),
        ],
      ),
      body: Column(
        children: [
          Card(
            margin: const EdgeInsets.all(16),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Type de rapport',
                      style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 16),
                  SegmentedButton<ExpenseReportType>(
                    segments: const [
                      ButtonSegment(
                        value: ExpenseReportType.monthly,
                        label: Text('Mensuel'),
                        icon: Icon(Icons.calendar_month),
                      ),
                      ButtonSegment(
                        value: ExpenseReportType.yearly,
                        label: Text('Annuel'),
                        icon: Icon(Icons.calendar_today),
                      ),
                      ButtonSegment(
                        value: ExpenseReportType.category,
                        label: Text('Par catégorie'),
                        icon: Icon(Icons.category),
                      ),
                      ButtonSegment(
                        value: ExpenseReportType.supplier,
                        label: Text('Par fournisseur'),
                        icon: Icon(Icons.business),
                      ),
                    ],
                    selected: {selectedReport.value},
                    onSelectionChanged: (Set<ExpenseReportType> newSelection) {
                      selectedReport.value = newSelection.first;
                    },
                  ),
                ],
              ),
            ),
          ),
          Expanded(
            child: _buildReportContent(
                context, selectedReport.value, amountFormatter),
          ),
        ],
      ),
    );
  }

  Widget _buildReportContent(BuildContext context, ExpenseReportType reportType,
      NumberFormat amountFormatter) {
    switch (reportType) {
      case ExpenseReportType.monthly:
        return _MonthlyReport(amountFormatter: amountFormatter);
      case ExpenseReportType.yearly:
        return _YearlyReport(amountFormatter: amountFormatter);
      case ExpenseReportType.category:
        return _CategoryReport(amountFormatter: amountFormatter);
      case ExpenseReportType.supplier:
        return _SupplierReport(amountFormatter: amountFormatter);
    }
  }
}

class _MonthlyReport extends StatelessWidget {
  const _MonthlyReport({required this.amountFormatter});
  final NumberFormat amountFormatter;

  @override
  Widget build(BuildContext context) {
    final months = [
      'Janvier',
      'Février',
      'Mars',
      'Avril',
      'Mai',
      'Juin',
      'Juillet',
      'Août',
      'Septembre',
      'Octobre',
      'Novembre',
      'Décembre'
    ];

    return Card(
      margin: const EdgeInsets.all(16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Dépenses mensuelles 2025',
                style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 24),
            Expanded(
              child: ListView.separated(
                itemCount: 12,
                separatorBuilder: (_, __) => const Divider(),
                itemBuilder: (context, index) {
                  final amount = 30000 + (index * 2500) + (index % 3 * 1000);
                  final growth = -5 + (index * 2);
                  return ListTile(
                    leading: CircleAvatar(
                      child: Text('${index + 1}'),
                    ),
                    title: Text(months[index]),
                    subtitle: Row(
                      children: [
                        Icon(
                          growth >= 0 ? Icons.trending_up : Icons.trending_down,
                          size: 16,
                          color: growth >= 0 ? Colors.red : Colors.green,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '${growth.abs()}% vs mois précédent',
                          style: TextStyle(
                            color: growth >= 0 ? Colors.red : Colors.green,
                          ),
                        ),
                      ],
                    ),
                    trailing: Text(
                      amountFormatter.format(amount),
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            color: Colors.red,
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                  );
                },
              ),
            ),
            const Divider(),
            ListTile(
              title: const Text('TOTAL ANNUEL',
                  style: TextStyle(fontWeight: FontWeight.bold)),
              trailing: Text(
                amountFormatter.format(450000),
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      color: Colors.red,
                      fontWeight: FontWeight.bold,
                    ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _YearlyReport extends StatelessWidget {
  const _YearlyReport({required this.amountFormatter});
  final NumberFormat amountFormatter;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.all(16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Comparaison annuelle',
                style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 24),
            Expanded(
              child: ListView.builder(
                itemCount: 5,
                itemBuilder: (context, index) {
                  final year = 2025 - index;
                  final amount = 450000 - (index * 35000);
                  final growth = index == 0 ? 0 : 8 - (index * 2);
                  return Card(
                    margin: const EdgeInsets.only(bottom: 12),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                year.toString(),
                                style: Theme.of(context).textTheme.titleLarge,
                              ),
                              Text(
                                amountFormatter.format(amount),
                                style: Theme.of(context)
                                    .textTheme
                                    .titleLarge
                                    ?.copyWith(
                                      color: Colors.red,
                                      fontWeight: FontWeight.bold,
                                    ),
                              ),
                            ],
                          ),
                          if (index > 0) ...[
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                Icon(
                                  growth >= 0
                                      ? Icons.trending_up
                                      : Icons.trending_down,
                                  size: 20,
                                  color:
                                      growth >= 0 ? Colors.red : Colors.green,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  '${growth.abs()}% vs ${year - 1}',
                                  style: TextStyle(
                                    color:
                                        growth >= 0 ? Colors.red : Colors.green,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CategoryReport extends StatelessWidget {
  const _CategoryReport({required this.amountFormatter});
  final NumberFormat amountFormatter;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.all(16),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: DataTable(
          columns: const [
            DataColumn(label: Text('Catégorie')),
            DataColumn(label: Text('Nombre')),
            DataColumn(label: Text('Montant')),
            DataColumn(label: Text('Part')),
            DataColumn(label: Text('Évolution')),
          ],
          rows: _buildCategoryRows(amountFormatter),
        ),
      ),
    );
  }

  List<DataRow> _buildCategoryRows(NumberFormat amountFormatter) {
    final categories = [
      {
        'name': 'Salaires',
        'count': 12,
        'amount': 250000,
        'part': 55,
        'growth': 3
      },
      {'name': 'Loyer', 'count': 12, 'amount': 96000, 'part': 21, 'growth': 0},
      {
        'name': 'Fournitures',
        'count': 156,
        'amount': 45000,
        'part': 10,
        'growth': -5
      },
      {
        'name': 'Marketing',
        'count': 24,
        'amount': 32000,
        'part': 7,
        'growth': 12
      },
      {
        'name': 'Transport',
        'count': 89,
        'amount': 15000,
        'part': 3,
        'growth': -2
      },
      {'name': 'Autres', 'count': 234, 'amount': 12000, 'part': 4, 'growth': 1},
    ];

    return categories.map((cat) {
      final growth = cat['growth'] as int;
      return DataRow(cells: [
        DataCell(Text(cat['name'] as String)),
        DataCell(Text('${cat['count']}')),
        DataCell(Text(amountFormatter.format(cat['amount']))),
        DataCell(Text('${cat['part']}%')),
        DataCell(
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                growth >= 0 ? Icons.arrow_upward : Icons.arrow_downward,
                size: 16,
                color: growth >= 0 ? Colors.red : Colors.green,
              ),
              Text(
                '${growth.abs()}%',
                style: TextStyle(
                  color: growth >= 0 ? Colors.red : Colors.green,
                ),
              ),
            ],
          ),
        ),
      ]);
    }).toList();
  }
}

class _SupplierReport extends StatelessWidget {
  const _SupplierReport({required this.amountFormatter});
  final NumberFormat amountFormatter;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.all(16),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: DataTable(
          columns: const [
            DataColumn(label: Text('Fournisseur')),
            DataColumn(label: Text('Nombre')),
            DataColumn(label: Text('Montant total')),
            DataColumn(label: Text('Moyenne')),
            DataColumn(label: Text('Dernier paiement')),
          ],
          rows: List.generate(
            10,
            (index) {
              final count = 5 + index * 3;
              final total = 5000 + (index * 2345.67);
              final avg = total / count;
              return DataRow(cells: [
                DataCell(Text('Fournisseur ${index + 1}')),
                DataCell(Text('$count')),
                DataCell(Text(amountFormatter.format(total))),
                DataCell(Text(amountFormatter.format(avg))),
                DataCell(Text('${index + 1}/02/2025')),
              ]);
            },
          ),
        ),
      ),
    );
  }
}
