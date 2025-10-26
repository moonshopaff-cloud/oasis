import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:intl/intl.dart';

class BankingTransactionsPage extends HookConsumerWidget {
  const BankingTransactionsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final amountFormatter = NumberFormat.currency(locale: 'fr_FR', symbol: '€');
    final dateFormatter = DateFormat('dd/MM/yyyy');
    final searchController = useTextEditingController();
    final selectedAccount = useState<String>('Tous');
    final selectedType = useState<String>('Tous');

    return Scaffold(
      appBar: AppBar(
        title: const Text('Transactions bancaires'),
        actions: [
          IconButton(
            icon: const Icon(Icons.sync),
            onPressed: () {},
            tooltip: 'Synchroniser',
          ),
          IconButton(
            icon: const Icon(Icons.download),
            onPressed: () {},
            tooltip: 'Exporter',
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
                children: [
                  TextField(
                    controller: searchController,
                    decoration: InputDecoration(
                      hintText: 'Rechercher une transaction...',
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
                          value: selectedAccount.value,
                          decoration: const InputDecoration(
                            labelText: 'Compte',
                            border: OutlineInputBorder(),
                          ),
                          items: [
                            'Tous',
                            'Compte courant principal',
                            'Compte épargne',
                            'Compte pro TPE',
                            'Compte réserve'
                          ]
                              .map((account) => DropdownMenuItem(
                                  value: account, child: Text(account)))
                              .toList(),
                          onChanged: (value) {
                            if (value != null) selectedAccount.value = value;
                          },
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          value: selectedType.value,
                          decoration: const InputDecoration(
                            labelText: 'Type',
                            border: OutlineInputBorder(),
                          ),
                          items: [
                            'Tous',
                            'Crédit',
                            'Débit',
                            'Virement',
                            'Prélèvement',
                            'Carte bancaire'
                          ]
                              .map((type) => DropdownMenuItem(
                                  value: type, child: Text(type)))
                              .toList(),
                          onChanged: (value) {
                            if (value != null) selectedType.value = value;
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
                      DataColumn(label: Text('Date valeur')),
                      DataColumn(label: Text('Compte')),
                      DataColumn(label: Text('Type')),
                      DataColumn(label: Text('Libellé')),
                      DataColumn(label: Text('Tiers')),
                      DataColumn(label: Text('Débit')),
                      DataColumn(label: Text('Crédit')),
                      DataColumn(label: Text('Solde')),
                      DataColumn(label: Text('Statut')),
                      DataColumn(label: Text('Actions')),
                    ],
                    rows: List.generate(
                      30,
                      (index) {
                        final date =
                            DateTime.now().subtract(Duration(days: index));
                        final valueDate = date.add(const Duration(days: 1));
                        final isCredit = index % 3 == 0;
                        final amount = 500 + (index * 234.56);
                        final balance = 85000 - (index * 1000);
                        final statuses = [
                          'Rapproché',
                          'En attente',
                          'Non rapproché'
                        ];
                        final status = statuses[index % 3];
                        final types = [
                          'Virement',
                          'Prélèvement',
                          'Carte bancaire',
                          'Chèque',
                          'Virement SEPA'
                        ];
                        final type = types[index % types.length];

                        return DataRow(
                          cells: [
                            DataCell(Text(dateFormatter.format(date))),
                            DataCell(Text(dateFormatter.format(valueDate))),
                            DataCell(const Text('Compte courant')),
                            DataCell(Text(type)),
                            DataCell(Text('Transaction ${index + 1}')),
                            DataCell(Text('Tiers ${index + 1}')),
                            DataCell(
                              Text(
                                isCredit ? '' : amountFormatter.format(amount),
                                style: const TextStyle(
                                  color: Colors.red,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            DataCell(
                              Text(
                                isCredit ? amountFormatter.format(amount) : '',
                                style: const TextStyle(
                                  color: Colors.green,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            DataCell(
                              Text(
                                amountFormatter.format(balance),
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            DataCell(
                              Chip(
                                label: Text(status),
                                visualDensity: VisualDensity.compact,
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
                                    icon: const Icon(Icons.check_circle),
                                    onPressed: () {},
                                    tooltip: 'Rapprocher',
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.edit),
                                    onPressed: () {},
                                    tooltip: 'Modifier',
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
      case 'Rapproché':
        return Colors.green;
      case 'En attente':
        return Colors.orange;
      case 'Non rapproché':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }
}
