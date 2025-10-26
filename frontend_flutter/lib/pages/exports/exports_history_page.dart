import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:oasis/providers/exports_history_provider.dart';

class ExportsHistoryPage extends HookConsumerWidget {
  const ExportsHistoryPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final historyAsync = ref.watch(exportsHistoryProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Historique des exports')),
      body: historyAsync.when(
        data: (items) {
          if (items.isEmpty) {
            return const Center(child: Text('Aucun export enregistre.'));
          }
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: items.length,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final export = items[index];
              return Card(
                child: ListTile(
                  leading: const Icon(Icons.history),
                  title: Text('Type: ${export.type.toUpperCase()}'),
                  subtitle: Text(
                      'Statut: ${export.status} - ${export.createdAt.toIso8601String()}'),
                ),
              );
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(child: Text('Erreur: $error')),
      ),
    );
  }
}
