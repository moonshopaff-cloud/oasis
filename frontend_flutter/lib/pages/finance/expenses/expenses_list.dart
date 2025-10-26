import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:intl/intl.dart';

class ExpensesListPage extends HookConsumerWidget {
  const ExpensesListPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final amountFormatter = NumberFormat.currency(locale: 'fr_FR', symbol: '€');
    final dateFormatter = DateFormat('dd/MM/yyyy');
    final searchController = useTextEditingController();
    final selectedCategory = useState<String>('Toutes');
    final selectedStatus = useState<String>('Tous');

    return Scaffold(
      appBar: AppBar(
        title: const Text('Liste des dépenses'),
        actions: [
          IconButton(
            icon: const Icon(Icons.filter_list),
            onPressed: () {},
          ),
          IconButton(
            icon: const Icon(Icons.download),
            onPressed: () {},
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {},
        icon: const Icon(Icons.add),
        label: const Text('Nouvelle dépense'),
      ),
      body: Column(
        children: [
          Card(
            margin: const EdgeInsets.all(16),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  TextField(
                    controller: searchController,
                    decoration: InputDecoration(
                      hintText: 'Rechercher une dépense...',
                      prefixIcon: const Icon(Icons.search),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          value: selectedCategory.value,
                          decoration: const InputDecoration(
                            labelText: 'Catégorie',
                            border: OutlineInputBorder(),
                          ),
                          items: [
                            'Toutes',
                            'Salaires',
                            'Loyer',
                            'Fournitures',
                            'Marketing',
                            'Transport',
                            'Autres'
                          ]
                              .map((cat) => DropdownMenuItem(
                                  value: cat, child: Text(cat)))
                              .toList(),
                          onChanged: (value) {
                            if (value != null) selectedCategory.value = value;
                          },
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          value: selectedStatus.value,
                          decoration: const InputDecoration(
                            labelText: 'Statut',
                            border: OutlineInputBorder(),
                          ),
                          items: ['Tous', 'Payée', 'En attente', 'Annulée']
                              .map((status) => DropdownMenuItem(
                                  value: status, child: Text(status)))
                              .toList(),
                          onChanged: (value) {
                            if (value != null) selectedStatus.value = value;
                          },
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          Expanded(
            child: Card(
              margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: SingleChildScrollView(
                  child: DataTable(
                    columns: const [
                      DataColumn(label: Text('Date')),
                      DataColumn(label: Text('Référence')),
                      DataColumn(label: Text('Libellé')),
                      DataColumn(label: Text('Catégorie')),
                      DataColumn(label: Text('Fournisseur')),
                      DataColumn(label: Text('Montant')),
                      DataColumn(label: Text('Statut')),
                      DataColumn(label: Text('Actions')),
                    ],
                    rows: List.generate(
                      20,
                      (index) {
                        final date =
                            DateTime.now().subtract(Duration(days: index * 3));
                        final amount = 500 + (index * 123.45);
                        final categories = [
                          'Salaires',
                          'Loyer',
                          'Fournitures',
                          'Marketing',
                          'Transport'
                        ];
                        final statuses = ['Payée', 'En attente', 'Annulée'];
                        final status = statuses[index % 3];

                        return DataRow(
                          cells: [
                            DataCell(Text(dateFormatter.format(date))),
                            DataCell(Text(
                                'EXP-${(index + 1).toString().padLeft(4, '0')}')),
                            DataCell(Text('Dépense ${index + 1}')),
                            DataCell(
                                Text(categories[index % categories.length])),
                            DataCell(Text('Fournisseur ${index + 1}')),
                            DataCell(
                              Text(
                                amountFormatter.format(amount),
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: Colors.red,
                                ),
                              ),
                            ),
                            DataCell(
                              Chip(
                                label: Text(status),
                                backgroundColor:
                                    _statusColor(status).withValues(alpha: 0.2),
                                labelStyle:
                                    TextStyle(color: _statusColor(status)),
                              ),
                            ),
                            DataCell(
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  IconButton(
                                    icon: const Icon(Icons.visibility),
                                    onPressed: () {},
                                    tooltip: 'Voir',
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.edit),
                                    onPressed: () {},
                                    tooltip: 'Modifier',
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.delete),
                                    onPressed: () {},
                                    tooltip: 'Supprimer',
                                  ),
                                ],
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Color _statusColor(String status) {
    switch (status) {
      case 'Payée':
        return Colors.green;
      case 'En attente':
        return Colors.orange;
      case 'Annulée':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }
}
