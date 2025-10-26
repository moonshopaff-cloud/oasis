import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:oasis/router/app_routes.dart';

class TablesDashboardPage extends HookConsumerWidget {
  const TablesDashboardPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(title: const Text('Gestion des tables')),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Row(
            children: [
              Expanded(
                child: Card(
                  color: Colors.green.withValues(alpha: 0.1),
                  child: const Padding(
                    padding: EdgeInsets.all(20),
                    child: Column(
                      children: [
                        Icon(Icons.table_restaurant,
                            size: 40, color: Colors.green),
                        SizedBox(height: 8),
                        Text('12',
                            style: TextStyle(
                                fontSize: 32,
                                fontWeight: FontWeight.bold,
                                color: Colors.green)),
                        Text('Tables libres'),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Card(
                  color: Colors.orange.withValues(alpha: 0.1),
                  child: const Padding(
                    padding: EdgeInsets.all(20),
                    child: Column(
                      children: [
                        Icon(Icons.people, size: 40, color: Colors.orange),
                        SizedBox(height: 8),
                        Text('8',
                            style: TextStyle(
                                fontSize: 32,
                                fontWeight: FontWeight.bold,
                                color: Colors.orange)),
                        Text('Tables occupées'),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Card(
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
                      OutlinedButton.icon(
                        onPressed: () =>
                            context.push(AppRoutePath.tablesFloorPlan),
                        icon: const Icon(Icons.map),
                        label: const Text('Plan de salle'),
                      ),
                      OutlinedButton.icon(
                        onPressed: () =>
                            context.push(AppRoutePath.tablesReservations),
                        icon: const Icon(Icons.event),
                        label: const Text('Réservations'),
                      ),
                      OutlinedButton.icon(
                        onPressed: () =>
                            context.push(AppRoutePath.tablesStatus),
                        icon: const Icon(Icons.visibility),
                        label: const Text('État en temps réel'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
