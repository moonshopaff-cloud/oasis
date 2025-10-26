import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/favorites_provider.dart';

class FavoritesPage extends ConsumerWidget {
  const FavoritesPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final favs = ref.watch(favoritesProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Favoris')),
      body: Padding(
        padding: const EdgeInsets.all(12),
        child: favs.when(
          data: (items) {
            if (items.isEmpty) {
              return const Center(child: Text('Aucun favori pour le moment'));
            }
            return ListView.separated(
              itemCount: items.length,
              separatorBuilder: (_, __) => const Divider(height: 1),
              itemBuilder: (context, index) {
                final it = items[index];
                return ListTile(
                  leading: const Icon(Icons.star, color: Colors.amber),
                  title: Text(it.label),
                  subtitle: Text('${it.type} • ${it.refId}'),
                  trailing: IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () =>
                        ref.read(favoritesProvider.notifier).removeById(it.id),
                    tooltip: 'Retirer des favoris',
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
          await ref.read(favoritesProvider.notifier).add(
                FavoriteItem(
                    refId: 'demo-001',
                    type: 'document',
                    label: 'Devis DEMO-001'),
              );
        },
        icon: const Icon(Icons.add),
        label: const Text('Ajouter exemple'),
      ),
    );
  }
}
