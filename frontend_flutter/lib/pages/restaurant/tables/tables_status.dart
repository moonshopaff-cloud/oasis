import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

class TablesStatusPage extends HookConsumerWidget {
  const TablesStatusPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(title: const Text('État des tables en temps réel')),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: 20,
        itemBuilder: (context, index) {
          final status = index % 3 == 0
              ? 'Occupée'
              : (index % 3 == 1 ? 'Réservée' : 'Libre');
          final color = index % 3 == 0
              ? Colors.orange
              : (index % 3 == 1 ? Colors.blue : Colors.green);
          return Card(
            margin: const EdgeInsets.only(bottom: 12),
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: color.withValues(alpha: 0.2),
                child: Icon(Icons.table_restaurant, color: color),
              ),
              title: Text('Table ${index + 1}'),
              subtitle: Text('Capacité: ${2 + index % 6} personnes'),
              trailing: Chip(
                label: Text(status),
                backgroundColor: color.withValues(alpha: 0.2),
                labelStyle: TextStyle(color: color),
              ),
            ),
          );
        },
      ),
    );
  }
}
