import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/trash_provider.dart';

class TrashPage extends ConsumerWidget {
  const TrashPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final trash = ref.watch(trashProvider);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Corbeille'),
        actions: [
          IconButton(
            onPressed: () => ref.read(trashProvider.notifier).clear(),
            icon: const Icon(Icons.delete_forever_outlined),
            tooltip: 'Vider la corbeille',
          )
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(12),
        child: trash.when(
          data: (items) {
            if (items.isEmpty) {
              return const Center(child: Text('La corbeille est vide'));
            }
            return ListView.separated(
              itemCount: items.length,
              separatorBuilder: (_, __) => const Divider(height: 1),
              itemBuilder: (context, index) {
                final it = items[index];
                return ListTile(
                  leading: const Icon(Icons.delete_outline),
                  title: Text(it.label),
                  subtitle: Text('${it.type} • ${it.refId}'),
                  trailing: Wrap(
                    spacing: 8,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.restore_outlined),
                        tooltip: 'Restaurer',
                        onPressed: () =>
                            ref.read(trashProvider.notifier).restore(it.id),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete_forever_outlined),
                        tooltip: 'Supprimer définitivement',
                        onPressed: () => ref
                            .read(trashProvider.notifier)
                            .deleteForever(it.id),
                      ),
                    ],
                  ),
                );
              },
            );
          },
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Center(child: Text('Erreur: $e')),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          // Ajoute un exemple pour la démo
          await ref.read(trashProvider.notifier).add(
                TrashItem(
                    refId: 'deleted-001',
                    type: 'document',
                    label: 'Facture DEL-001'),
              );
        },
        icon: const Icon(Icons.add),
        label: const Text('Ajouter exemple'),
      ),
    );
  }
}
