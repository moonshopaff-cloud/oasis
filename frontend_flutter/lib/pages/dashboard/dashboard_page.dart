import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:oasis/modules/clients/presentation/providers/clients_provider.dart';
import 'package:oasis/providers/dashboard_provider.dart';
import 'package:oasis/providers/documents_provider.dart';

class DashboardPage extends HookConsumerWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final metricsAsync = ref.watch(dashboardMetricsProvider);
    final invoicesAsync =
        ref.watch(documentsProvider(DocumentTypeFilter.invoice));
    final quotesAsync = ref.watch(documentsProvider(DocumentTypeFilter.quote));
    final clientsAsync = ref.watch(clientsProvider);

    final amountFormatter = useMemoized(
      () => NumberFormat.currency(locale: 'fr_FR', symbol: 'EUR '),
      const [],
    );
    final dateFormatter = useMemoized(
      () => DateFormat('dd/MM/yyyy'),
      const [],
    );

    Future<void> handleRefresh() async {
      ref.invalidate(dashboardMetricsProvider);
      ref.invalidate(documentsProvider(DocumentTypeFilter.invoice));
      ref.invalidate(documentsProvider(DocumentTypeFilter.quote));
      ref.invalidate(clientsProvider);
      await Future<void>.delayed(const Duration(milliseconds: 250));
    }

    final isShort = MediaQuery.sizeOf(context).height <= 800;
    return RefreshIndicator(
      onRefresh: handleRefresh,
      child: ListView(
        padding: EdgeInsets.all(isShort ? 16 : 24),
        children: [
          metricsAsync.when(
            data: (metrics) => _KpiGrid(
              cards: [
                _KpiData(
                  title: 'CA 30 derniers jours',
                  value: amountFormatter.format(metrics.revenue),
                ),
                _KpiData(
                  title: 'Factures en retard',
                  value: metrics.overdueInvoices.toString(),
                ),
                _KpiData(
                  title: 'Devis a envoyer',
                  value: metrics.pendingQuotes.toString(),
                ),
                _KpiData(
                  title: 'Nouveaux clients',
                  value: metrics.clientsCount.toString(),
                ),
              ],
            ),
            loading: () => const _KpiSkeleton(),
            error: (error, _) => _ErrorCard(
                message: 'Impossible de charger les indicateurs: $error'),
          ),
          SizedBox(height: isShort ? 16 : 24),
          invoicesAsync.when(
            data: (items) => _SectionCard(
              title: 'Factures recentes',
              emptyPlaceholder: 'Aucune facture pour le moment.',
              children: items.take(5).map((invoice) {
                return ListTile(
                  leading: const Icon(Icons.receipt_outlined),
                  title: Text(invoice.number.isEmpty
                      ? 'Facture ${invoice.id.substring(0, 6)}'
                      : invoice.number),
                  subtitle: Text(
                    'Statut: ${invoice.status} - Echeance: ${invoice.dueAt != null ? dateFormatter.format(invoice.dueAt!) : '-'}',
                  ),
                  trailing:
                      Text(amountFormatter.format(invoice.totalTtc.toDouble())),
                );
              }).toList(),
            ),
            loading: () => const _SectionSkeleton(),
            error: (error, _) => _ErrorCard(
                message: 'Erreur de chargement des factures: $error'),
          ),
          SizedBox(height: isShort ? 16 : 24),
          quotesAsync.when(
            data: (items) {
              final pending = items
                  .where((quote) =>
                      quote.status == 'draft' || quote.status == 'sent')
                  .take(5);
              return _SectionCard(
                title: 'Devis a suivre',
                emptyPlaceholder: 'Aucun devis en attente.',
                children: pending
                    .map(
                      (quote) => ListTile(
                        leading: const Icon(Icons.request_quote_outlined),
                        title: Text(quote.number.isEmpty
                            ? 'Devis ${quote.id.substring(0, 6)}'
                            : quote.number),
                        subtitle: Text(
                          'Statut: ${quote.status} - Emission: ${quote.issuedAt != null ? dateFormatter.format(quote.issuedAt!) : '-'}',
                        ),
                        trailing: Text(
                            amountFormatter.format(quote.totalTtc.toDouble())),
                      ),
                    )
                    .toList(),
              );
            },
            loading: () => const _SectionSkeleton(),
            error: (error, _) =>
                _ErrorCard(message: 'Erreur de chargement des devis: $error'),
          ),
          SizedBox(height: isShort ? 16 : 24),
          clientsAsync.when(
            data: (clients) => _SectionCard(
              title: 'Derniers clients',
              emptyPlaceholder: 'Ajoutez vos premiers clients pour commencer.',
              children: clients.take(5).map((client) {
                return ListTile(
                  leading:
                      const CircleAvatar(child: Icon(Icons.person_outline)),
                  title: Text(client.displayName.isEmpty
                      ? 'Client sans nom'
                      : client.displayName),
                  subtitle: Text(client.email.isEmpty
                      ? 'Email non renseigne'
                      : client.email),
                  trailing: Text(client.type.toUpperCase()),
                );
              }).toList(),
            ),
            loading: () => const _SectionSkeleton(),
            error: (error, _) =>
                _ErrorCard(message: 'Erreur de chargement des clients: $error'),
          ),
        ],
      ),
    );
  }
}

class _KpiData {
  const _KpiData({required this.title, required this.value});

  final String title;
  final String value;
}

class _KpiGrid extends StatelessWidget {
  const _KpiGrid({required this.cards});

  final List<_KpiData> cards;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= 960;
        final crossAxisCount =
            isWide ? 4 : (constraints.maxWidth >= 600 ? 2 : 1);

        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: crossAxisCount,
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
            childAspectRatio: 3,
          ),
          itemCount: cards.length,
          itemBuilder: (context, index) {
            final card = cards[index];
            return Card(
              elevation: 0,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(card.title,
                        style: Theme.of(context).textTheme.titleSmall),
                    const SizedBox(height: 8),
                    Text(
                      card.value,
                      style: Theme.of(context).textTheme.headlineMedium,
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({
    required this.title,
    required this.children,
    required this.emptyPlaceholder,
  });

  final String title;
  final List<Widget> children;
  final String emptyPlaceholder;

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding:
            EdgeInsets.all(MediaQuery.sizeOf(context).height <= 800 ? 16 : 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(title, style: Theme.of(context).textTheme.titleMedium),
                IconButton(
                  icon: const Icon(Icons.refresh),
                  onPressed: () {
                    Scrollable.ensureVisible(context,
                        duration: const Duration(milliseconds: 200));
                  },
                ),
              ],
            ),
            SizedBox(
                height: MediaQuery.sizeOf(context).height <= 800 ? 12 : 16),
            if (children.isEmpty)
              Text(emptyPlaceholder,
                  style: Theme.of(context).textTheme.bodySmall)
            else
              ...children,
          ],
        ),
      ),
    );
  }
}

class _KpiSkeleton extends StatelessWidget {
  const _KpiSkeleton();

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= 960;
        final crossAxisCount =
            isWide ? 4 : (constraints.maxWidth >= 600 ? 2 : 1);
        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: crossAxisCount,
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
            childAspectRatio: 3,
          ),
          itemCount: crossAxisCount,
          itemBuilder: (_, __) => const _ShimmerBox(height: double.infinity),
        );
      },
    );
  }
}

class _SectionSkeleton extends StatelessWidget {
  const _SectionSkeleton();

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: const Padding(
        padding: EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _ShimmerBox(height: 20, width: 160),
            SizedBox(height: 16),
            _ShimmerBox(height: 56),
            SizedBox(height: 12),
            _ShimmerBox(height: 56),
            SizedBox(height: 12),
            _ShimmerBox(height: 56),
          ],
        ),
      ),
    );
  }
}

class _ShimmerBox extends StatelessWidget {
  const _ShimmerBox({required this.height, this.width});

  final double height;
  final double? width;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      width: width,
      decoration: BoxDecoration(
        color: Theme.of(context)
            .colorScheme
            .surfaceContainerHighest
            .withValues(alpha: 0.4),
        borderRadius: BorderRadius.circular(8),
      ),
    );
  }
}

class _ErrorCard extends StatelessWidget {
  const _ErrorCard({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Theme.of(context).colorScheme.errorContainer,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Text(
          message,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.onErrorContainer,
              ),
        ),
      ),
    );
  }
}
