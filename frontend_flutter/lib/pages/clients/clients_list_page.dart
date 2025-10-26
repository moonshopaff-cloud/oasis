import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:oasis/modules/clients/presentation/providers/clients_provider.dart';
import 'package:oasis/providers/favorites_provider.dart';
import 'package:oasis/router/app_routes.dart';

class ClientsListPage extends HookConsumerWidget {
  const ClientsListPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final searchQuery = useState('');
    final clientsAsync = ref.watch(clientsProvider);

    Future<void> handleRefresh() async {
      ref.invalidate(clientsProvider);
      await Future<void>.delayed(const Duration(milliseconds: 200));
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Clients'),
        actions: [
          FilledButton.icon(
            onPressed: () => context.push(AppRoutePath.clientEdit),
            icon: const Icon(Icons.add),
            label: const Text('Nouveau client'),
          ),
          const SizedBox(width: 16),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: handleRefresh,
        child: clientsAsync.when(
          data: (clients) {
            final filtered = clients.where((client) {
              final query = searchQuery.value.toLowerCase();
              if (query.isEmpty) return true;
              return client.displayName.toLowerCase().contains(query) ||
                  client.email.toLowerCase().contains(query);
            }).toList();

            return ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(16),
              children: [
                TextField(
                  decoration: InputDecoration(
                    prefixIcon: const Icon(Icons.search),
                    hintText: 'Rechercher par nom ou email',
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                  onChanged: (value) => searchQuery.value = value,
                ),
                const SizedBox(height: 16),
                Card(
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: DataTable(
                      columns: const [
                        DataColumn(label: Text('Nom')),
                        DataColumn(label: Text('Email')),
                        DataColumn(label: Text('Type')),
                        DataColumn(label: Text('Actions')),
                      ],
                      rows: filtered.map((client) {
                        final favs = ref.watch(favoritesProvider).value ??
                            const <FavoriteItem>[];
                        final isFav = favs.any(
                            (f) => f.refId == client.id && f.type == 'client');
                        return DataRow(
                          cells: [
                            DataCell(Text(client.displayName.isEmpty
                                ? 'Sans nom'
                                : client.displayName)),
                            DataCell(Text(
                                client.email.isEmpty ? '-' : client.email)),
                            DataCell(Text(client.type.toUpperCase())),
                            DataCell(Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  tooltip: 'Modifier',
                                  onPressed: () => context.push(
                                      AppRoutePath.clientEdit,
                                      extra: client.id),
                                  icon: const Icon(Icons.edit_outlined),
                                ),
                                IconButton(
                                  tooltip: isFav
                                      ? 'Retirer des favoris'
                                      : 'Ajouter aux favoris',
                                  onPressed: () => ref
                                      .read(favoritesProvider.notifier)
                                      .toggle(
                                        FavoriteItem(
                                          refId: client.id,
                                          type: 'client',
                                          label: client.displayName,
                                        ),
                                      ),
                                  icon: Icon(
                                      isFav ? Icons.star : Icons.star_border),
                                  color: isFav ? Colors.amber : null,
                                ),
                              ],
                            )),
                          ],
                        );
                      }).toList(),
                    ),
                  ),
                ),
              ],
            );
          },
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, _) => Center(
            child: Padding(
              padding: const EdgeInsets.all(32),
              child: Text('Impossible de charger les clients: $error'),
            ),
          ),
        ),
      ),
    );
  }
}
