import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:oasis/providers/documents_provider.dart';
import 'package:oasis/providers/favorites_provider.dart';
import 'package:oasis/providers/trash_provider.dart';
import 'package:oasis/router/app_routes.dart';

class InvoicesListPage extends HookConsumerWidget {
  const InvoicesListPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final documentsAsync =
        ref.watch(documentsProvider(DocumentTypeFilter.invoice));
    final searchQuery = useState('');
    final amountFormatter = useMemoized(
        () => NumberFormat.currency(locale: 'fr_FR', symbol: 'EUR '), const []);
    final dateFormatter = useMemoized(() => DateFormat('dd/MM/yyyy'), const []);

    Future<void> handleRefresh() async {
      ref.invalidate(documentsProvider(DocumentTypeFilter.invoice));
      await Future<void>.delayed(const Duration(milliseconds: 200));
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Factures')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push(AppRoutePath.invoiceEdit),
        icon: const Icon(Icons.add),
        label: const Text('Nouvelle facture'),
      ),
      body: RefreshIndicator(
        onRefresh: handleRefresh,
        child: documentsAsync.when(
          data: (documents) {
            final filtered = documents.where((doc) {
              final query = searchQuery.value.toLowerCase();
              if (query.isEmpty) return true;
              return doc.number.toLowerCase().contains(query) ||
                  doc.status.toLowerCase().contains(query);
            }).toList();

            return ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(16),
              children: [
                TextField(
                  decoration: InputDecoration(
                    prefixIcon: const Icon(Icons.search),
                    hintText: 'Rechercher une facture',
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
                        DataColumn(label: Text('Numero')),
                        DataColumn(label: Text('Statut')),
                        DataColumn(label: Text('Emission')),
                        DataColumn(label: Text('Echeance')),
                        DataColumn(label: Text('Montant TTC')),
                        DataColumn(label: Text('Actions')),
                      ],
                      rows: filtered.map((doc) {
                        final favs = ref.watch(favoritesProvider).value ??
                            const <FavoriteItem>[];
                        final isFav = favs.any(
                            (f) => f.refId == doc.id && f.type == 'invoice');
                        return DataRow(cells: [
                          DataCell(Text(doc.number.isEmpty
                              ? doc.id.substring(0, 8)
                              : doc.number)),
                          DataCell(Text(doc.status.toUpperCase())),
                          DataCell(Text(doc.issuedAt != null
                              ? dateFormatter.format(doc.issuedAt!)
                              : '-')),
                          DataCell(Text(doc.dueAt != null
                              ? dateFormatter.format(doc.dueAt!)
                              : '-')),
                          DataCell(Text(
                              amountFormatter.format(doc.totalTtc.toDouble()))),
                          DataCell(Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                tooltip: 'Modifier',
                                onPressed: () => context.push(
                                    AppRoutePath.invoiceEdit,
                                    extra: doc.id),
                                icon: const Icon(Icons.edit_outlined),
                              ),
                              IconButton(
                                tooltip: 'PDF',
                                onPressed: () => context.push(
                                    AppRoutePath.invoicePdf,
                                    extra: doc.id),
                                icon: const Icon(Icons.picture_as_pdf_outlined),
                              ),
                              IconButton(
                                tooltip: isFav
                                    ? 'Retirer des favoris'
                                    : 'Ajouter aux favoris',
                                onPressed: () =>
                                    ref.read(favoritesProvider.notifier).toggle(
                                          FavoriteItem(
                                            refId: doc.id,
                                            type: 'invoice',
                                            label: doc.number.isEmpty
                                                ? doc.id.substring(0, 8)
                                                : doc.number,
                                          ),
                                        ),
                                icon: Icon(
                                    isFav ? Icons.star : Icons.star_border),
                                color: isFav ? Colors.amber : null,
                              ),
                              IconButton(
                                tooltip: 'Envoyer à la corbeille',
                                onPressed: () async {
                                  final confirmed = await showDialog<bool>(
                                    context: context,
                                    builder: (ctx) => AlertDialog(
                                      title: const Text(
                                          'Envoyer à la corbeille ?'),
                                      content: Text(
                                          'Voulez-vous envoyer cette facture (${doc.number.isEmpty ? doc.id.substring(0, 8) : doc.number}) à la corbeille ?'),
                                      actions: [
                                        TextButton(
                                          onPressed: () =>
                                              Navigator.of(ctx).pop(false),
                                          child: const Text('Annuler'),
                                        ),
                                        FilledButton(
                                          onPressed: () =>
                                              Navigator.of(ctx).pop(true),
                                          child: const Text('Confirmer'),
                                        ),
                                      ],
                                    ),
                                  );
                                  if (confirmed == true) {
                                    await ref.read(trashProvider.notifier).add(
                                          TrashItem(
                                            refId: doc.id,
                                            type: 'invoice',
                                            label: doc.number.isEmpty
                                                ? doc.id.substring(0, 8)
                                                : doc.number,
                                          ),
                                        );
                                    if (context.mounted) {
                                      ScaffoldMessenger.of(context)
                                          .showSnackBar(
                                        const SnackBar(
                                            content: Text(
                                                'Facture envoyée à la corbeille')),
                                      );
                                    }
                                  }
                                },
                                icon: const Icon(Icons.delete_outline),
                              ),
                            ],
                          )),
                        ]);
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
                  child: Text('Erreur: $error'))),
        ),
      ),
    );
  }
}
