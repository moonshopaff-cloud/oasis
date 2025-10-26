import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:intl/intl.dart';

/// Journal comptable - Liste chronologique de toutes les écritures
class AccountingJournalPage extends HookConsumerWidget {
  const AccountingJournalPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedDateRange = useState<DateTimeRange?>(null);
    final selectedType = useState<JournalType?>(null);
    final amountFormatter = useMemoized(
      () => NumberFormat.currency(locale: 'fr_FR', symbol: '€'),
      const [],
    );
    final dateFormatter = useMemoized(
      () => DateFormat('dd/MM/yyyy'),
      const [],
    );

    // Données simulées
    final entries = [
      _JournalEntry(
        id: '1',
        date: DateTime.now().subtract(const Duration(hours: 2)),
        label: 'Vente - Facture #001',
        account: '411 - Clients',
        debit: 1200.00,
        credit: 0,
        type: JournalType.sales,
      ),
      _JournalEntry(
        id: '2',
        date: DateTime.now().subtract(const Duration(hours: 2)),
        label: 'Vente - Facture #001',
        account: '707 - Ventes de marchandises',
        debit: 0,
        credit: 1000.00,
        type: JournalType.sales,
      ),
      _JournalEntry(
        id: '3',
        date: DateTime.now().subtract(const Duration(hours: 2)),
        label: 'Vente - Facture #001 - TVA',
        account: '44571 - TVA collectée',
        debit: 0,
        credit: 200.00,
        type: JournalType.sales,
      ),
      _JournalEntry(
        id: '4',
        date: DateTime.now().subtract(const Duration(hours: 5)),
        label: 'Achat - Fournitures',
        account: '607 - Achats',
        debit: 350.00,
        credit: 0,
        type: JournalType.purchases,
      ),
      _JournalEntry(
        id: '5',
        date: DateTime.now().subtract(const Duration(hours: 5)),
        label: 'Achat - Fournitures',
        account: '401 - Fournisseurs',
        debit: 0,
        credit: 350.00,
        type: JournalType.purchases,
      ),
    ];

    final filteredEntries = entries.where((entry) {
      if (selectedType.value != null && entry.type != selectedType.value) {
        return false;
      }
      final range = selectedDateRange.value;
      if (range != null) {
        if (entry.date.isBefore(range.start) ||
            entry.date.isAfter(range.end.add(const Duration(days: 1)))) {
          return false;
        }
      }
      return true;
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Journal comptable'),
        actions: [
          IconButton(
            icon: const Icon(Icons.filter_list),
            onPressed: () async {
              final picked = await showDateRangePicker(
                context: context,
                firstDate: DateTime.now().subtract(const Duration(days: 365)),
                lastDate: DateTime.now(),
                initialDateRange: selectedDateRange.value,
              );
              if (picked != null) {
                selectedDateRange.value = picked;
              }
            },
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Column(
        children: [
          // Filtres
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surfaceContainerHighest,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Type de journal',
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                const SizedBox(height: 8),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      FilterChip(
                        label: const Text('Tous'),
                        selected: selectedType.value == null,
                        onSelected: (selected) {
                          if (selected) selectedType.value = null;
                        },
                      ),
                      const SizedBox(width: 8),
                      FilterChip(
                        label: const Text('Ventes'),
                        selected: selectedType.value == JournalType.sales,
                        onSelected: (selected) {
                          selectedType.value =
                              selected ? JournalType.sales : null;
                        },
                      ),
                      const SizedBox(width: 8),
                      FilterChip(
                        label: const Text('Achats'),
                        selected: selectedType.value == JournalType.purchases,
                        onSelected: (selected) {
                          selectedType.value =
                              selected ? JournalType.purchases : null;
                        },
                      ),
                      const SizedBox(width: 8),
                      FilterChip(
                        label: const Text('Banque'),
                        selected: selectedType.value == JournalType.bank,
                        onSelected: (selected) {
                          selectedType.value =
                              selected ? JournalType.bank : null;
                        },
                      ),
                      const SizedBox(width: 8),
                      FilterChip(
                        label: const Text('Opérations diverses'),
                        selected: selectedType.value == JournalType.misc,
                        onSelected: (selected) {
                          selectedType.value =
                              selected ? JournalType.misc : null;
                        },
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Liste des écritures
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Card(
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: DataTable(
                      columns: const [
                        DataColumn(label: Text('Date')),
                        DataColumn(label: Text('Libellé')),
                        DataColumn(label: Text('Compte')),
                        DataColumn(label: Text('Débit')),
                        DataColumn(label: Text('Crédit')),
                      ],
                      rows: filteredEntries.map((entry) {
                        return DataRow(
                          cells: [
                            DataCell(Text(dateFormatter.format(entry.date))),
                            DataCell(Text(entry.label)),
                            DataCell(Text(entry.account)),
                            DataCell(
                              Text(
                                entry.debit > 0
                                    ? amountFormatter.format(entry.debit)
                                    : '-',
                                style: TextStyle(
                                  color: entry.debit > 0 ? Colors.green : null,
                                  fontWeight:
                                      entry.debit > 0 ? FontWeight.bold : null,
                                ),
                              ),
                            ),
                            DataCell(
                              Text(
                                entry.credit > 0
                                    ? amountFormatter.format(entry.credit)
                                    : '-',
                                style: TextStyle(
                                  color: entry.credit > 0 ? Colors.red : null,
                                  fontWeight:
                                      entry.credit > 0 ? FontWeight.bold : null,
                                ),
                              ),
                            ),
                          ],
                        );
                      }).toList(),
                    ),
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

enum JournalType {
  sales,
  purchases,
  bank,
  misc,
}

class _JournalEntry {
  const _JournalEntry({
    required this.id,
    required this.date,
    required this.label,
    required this.account,
    required this.debit,
    required this.credit,
    required this.type,
  });

  final String id;
  final DateTime date;
  final String label;
  final String account;
  final double debit;
  final double credit;
  final JournalType type;
}
