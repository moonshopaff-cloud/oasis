import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:oasis/modules/clients/presentation/providers/clients_provider.dart';
import 'package:oasis/providers/documents_provider.dart';
import 'package:oasis/providers/members_provider.dart';
import 'package:oasis/providers/organisation_provider.dart';
import 'package:oasis/modules/products/presentation/providers/products_provider.dart';

class LimitsQuotaPage extends HookConsumerWidget {
  const LimitsQuotaPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final organisationAsync = ref.watch(organisationProvider);
    final membersCount = ref
        .watch(membersProvider)
        .maybeWhen(data: (list) => list.length, orElse: () => 0);
    final productsCount = ref
        .watch(productsProvider)
        .maybeWhen(data: (list) => list.length, orElse: () => 0);
    final clientsCount = ref
        .watch(clientsProvider)
        .maybeWhen(data: (list) => list.length, orElse: () => 0);
    final invoicesCount = ref
        .watch(documentsProvider(DocumentTypeFilter.invoice))
        .maybeWhen(data: (list) => list.length, orElse: () => 0);

    return Scaffold(
      appBar: AppBar(title: const Text('Quotas et limites')),
      body: organisationAsync.when(
        data: (org) {
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _QuotaTile(
                  label: 'Utilisateurs actifs',
                  used: membersCount,
                  limit: org.quotas.users),
              _QuotaTile(
                  label: 'Produits',
                  used: productsCount,
                  limit: org.quotas.products),
              _QuotaTile(
                  label: 'Clients',
                  used: clientsCount,
                  limit: org.quotas.clients),
              _QuotaTile(
                  label: 'Documents',
                  used: invoicesCount,
                  limit: org.quotas.documents),
              _QuotaTile(
                  label: 'Stockage (Mo)', used: 0, limit: org.quotas.storageMb),
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(child: Text('Erreur: $error')),
      ),
    );
  }
}

class _QuotaTile extends StatelessWidget {
  const _QuotaTile(
      {required this.label, required this.used, required this.limit});

  final String label;
  final int used;
  final int limit;

  @override
  Widget build(BuildContext context) {
    final progress = limit == 0 ? 0.0 : (used / limit).clamp(0.0, 1.0);
    return Card(
      child: ListTile(
        title: Text(label),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            LinearProgressIndicator(value: progress),
            const SizedBox(height: 8),
            Text('$used / ${limit == 0 ? 'illimite' : limit.toString()}'),
          ],
        ),
      ),
    );
  }
}
