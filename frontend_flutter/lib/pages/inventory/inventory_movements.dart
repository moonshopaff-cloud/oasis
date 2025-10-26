import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:intl/intl.dart';

/// Historique des mouvements de stock (entrées, sorties, transferts)
class InventoryMovementsPage extends HookConsumerWidget {
  const InventoryMovementsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedFilter = useState<MovementFilter>(MovementFilter.all);
    final selectedDateRange = useState<DateTimeRange?>(null);
    final dateFormatter = useMemoized(
      () => DateFormat('dd/MM/yyyy HH:mm'),
      const [],
    );

    // Données simulées - à remplacer par de vraies données
    final movements = [
      _MovementData(
        id: '1',
        product: 'Produit A',
        type: MovementType.entry,
        quantity: 50,
        reference: 'BC-2024-001',
        date: DateTime.now().subtract(const Duration(hours: 2)),
        user: 'Jean Dupont',
      ),
      _MovementData(
        id: '2',
        product: 'Produit B',
        type: MovementType.exit,
        quantity: -10,
        reference: 'BL-2024-045',
        date: DateTime.now().subtract(const Duration(hours: 5)),
        user: 'Marie Martin',
      ),
      _MovementData(
        id: '3',
        product: 'Produit C',
        type: MovementType.adjustment,
        quantity: 5,
        reference: 'ADJ-2024-003',
        date: DateTime.now().subtract(const Duration(days: 1)),
        user: 'Admin',
      ),
      _MovementData(
        id: '4',
        product: 'Produit A',
        type: MovementType.transfer,
        quantity: -20,
        reference: 'TR-2024-012',
        date: DateTime.now().subtract(const Duration(days: 1, hours: 3)),
        user: 'Jean Dupont',
      ),
      _MovementData(
        id: '5',
        product: 'Produit D',
        type: MovementType.entry,
        quantity: 100,
        reference: 'BC-2024-002',
        date: DateTime.now().subtract(const Duration(days: 2)),
        user: 'Marie Martin',
      ),
    ];

    final filteredMovements = movements.where((movement) {
      // Filtre par type
      if (selectedFilter.value != MovementFilter.all) {
        final typeMatches = switch (selectedFilter.value) {
          MovementFilter.entries => movement.type == MovementType.entry,
          MovementFilter.exits => movement.type == MovementType.exit,
          MovementFilter.adjustments =>
            movement.type == MovementType.adjustment,
          MovementFilter.transfers => movement.type == MovementType.transfer,
          MovementFilter.all => true,
        };
        if (!typeMatches) return false;
      }

      // Filtre par date
      final range = selectedDateRange.value;
      if (range != null) {
        if (movement.date.isBefore(range.start) ||
            movement.date.isAfter(range.end.add(const Duration(days: 1)))) {
          return false;
        }
      }

      return true;
    }).toList();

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
        title: const Text('Mouvements de stock'),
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
                  'Type de mouvement',
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                const SizedBox(height: 8),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      FilterChip(
                        label: const Text('Tous'),
                        selected: selectedFilter.value == MovementFilter.all,
                        onSelected: (selected) {
                          if (selected)
                            selectedFilter.value = MovementFilter.all;
                        },
                      ),
                      const SizedBox(width: 8),
                      FilterChip(
                        label: const Text('Entrées'),
                        selected:
                            selectedFilter.value == MovementFilter.entries,
                        onSelected: (selected) {
                          if (selected)
                            selectedFilter.value = MovementFilter.entries;
                        },
                      ),
                      const SizedBox(width: 8),
                      FilterChip(
                        label: const Text('Sorties'),
                        selected: selectedFilter.value == MovementFilter.exits,
                        onSelected: (selected) {
                          if (selected)
                            selectedFilter.value = MovementFilter.exits;
                        },
                      ),
                      const SizedBox(width: 8),
                      FilterChip(
                        label: const Text('Ajustements'),
                        selected:
                            selectedFilter.value == MovementFilter.adjustments,
                        onSelected: (selected) {
                          if (selected)
                            selectedFilter.value = MovementFilter.adjustments;
                        },
                      ),
                      const SizedBox(width: 8),
                      FilterChip(
                        label: const Text('Transferts'),
                        selected:
                            selectedFilter.value == MovementFilter.transfers,
                        onSelected: (selected) {
                          if (selected)
                            selectedFilter.value = MovementFilter.transfers;
                        },
                      ),
                    ],
                  ),
                ),
                if (selectedDateRange.value != null) ...[
                  const SizedBox(height: 12),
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

          // Liste des mouvements
          Expanded(
            child: filteredMovements.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.swap_horiz,
                          size: 64,
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'Aucun mouvement',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: filteredMovements.length,
                    itemBuilder: (context, index) {
                      final movement = filteredMovements[index];
                      final typeInfo = _getMovementTypeInfo(movement.type);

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
                                typeInfo.color.withValues(alpha: 0.1),
                            child: Icon(
                              typeInfo.icon,
                              color: typeInfo.color,
                            ),
                          ),
                          title: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  movement.product,
                                  style:
                                      Theme.of(context).textTheme.titleMedium,
                                ),
                              ),
                              Text(
                                '${movement.quantity > 0 ? '+' : ''}${movement.quantity}',
                                style: Theme.of(context)
                                    .textTheme
                                    .titleLarge
                                    ?.copyWith(
                                      color: movement.quantity > 0
                                          ? Colors.green
                                          : Colors.red,
                                      fontWeight: FontWeight.bold,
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
                                  Chip(
                                    label: Text(typeInfo.label),
                                    backgroundColor:
                                        typeInfo.color.withValues(alpha: 0.1),
                                    labelStyle: TextStyle(
                                      color: typeInfo.color,
                                      fontSize: 12,
                                    ),
                                    padding: EdgeInsets.zero,
                                    materialTapTargetSize:
                                        MaterialTapTargetSize.shrinkWrap,
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Row(
                                children: [
                                  Icon(
                                    Icons.receipt_outlined,
                                    size: 16,
                                    color: Theme.of(context)
                                        .colorScheme
                                        .onSurfaceVariant,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(movement.reference),
                                ],
                              ),
                              const SizedBox(height: 4),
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
                                  Text(dateFormatter.format(movement.date)),
                                  const SizedBox(width: 16),
                                  Icon(
                                    Icons.person_outline,
                                    size: 16,
                                    color: Theme.of(context)
                                        .colorScheme
                                        .onSurfaceVariant,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(movement.user),
                                ],
                              ),
                            ],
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

  _MovementTypeInfo _getMovementTypeInfo(MovementType type) {
    return switch (type) {
      MovementType.entry => _MovementTypeInfo(
          label: 'Entrée',
          icon: Icons.arrow_downward,
          color: Colors.green,
        ),
      MovementType.exit => _MovementTypeInfo(
          label: 'Sortie',
          icon: Icons.arrow_upward,
          color: Colors.red,
        ),
      MovementType.adjustment => _MovementTypeInfo(
          label: 'Ajustement',
          icon: Icons.tune,
          color: Colors.blue,
        ),
      MovementType.transfer => _MovementTypeInfo(
          label: 'Transfert',
          icon: Icons.swap_horiz,
          color: Colors.orange,
        ),
    };
  }
}

enum MovementFilter {
  all,
  entries,
  exits,
  adjustments,
  transfers,
}

enum MovementType {
  entry,
  exit,
  adjustment,
  transfer,
}

class _MovementData {
  const _MovementData({
    required this.id,
    required this.product,
    required this.type,
    required this.quantity,
    required this.reference,
    required this.date,
    required this.user,
  });

  final String id;
  final String product;
  final MovementType type;
  final int quantity;
  final String reference;
  final DateTime date;
  final String user;
}

class _MovementTypeInfo {
  const _MovementTypeInfo({
    required this.label,
    required this.icon,
    required this.color,
  });

  final String label;
  final IconData icon;
  final Color color;
}
