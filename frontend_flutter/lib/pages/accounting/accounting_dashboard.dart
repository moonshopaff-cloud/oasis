import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:oasis/router/app_routes.dart';

/// Dashboard comptable avec indicateurs financiers
class AccountingDashboardPage extends HookConsumerWidget {
  const AccountingDashboardPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final amountFormatter = useMemoized(
      () => NumberFormat.currency(locale: 'fr_FR', symbol: '€'),
      const [],
    );

    // Données simulées
    final revenue = 125000.00;
    final expenses = 78500.00;
    final profit = revenue - expenses;
    final pendingInvoices = 15;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Comptabilité'),
        actions: [
          IconButton(
            icon: const Icon(Icons.download_outlined),
            onPressed: () => context.push(AppRoutePath.accountingReports),
            tooltip: 'Rapports',
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          await Future<void>.delayed(const Duration(milliseconds: 200));
        },
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            // KPIs financiers
            _KpiGrid(
              cards: [
                _KpiData(
                  title: 'Chiffre d\'affaires',
                  value: amountFormatter.format(revenue),
                  icon: Icons.trending_up,
                  color: Colors.green,
                  subtitle: 'Ce mois',
                ),
                _KpiData(
                  title: 'Dépenses',
                  value: amountFormatter.format(expenses),
                  icon: Icons.trending_down,
                  color: Colors.red,
                  subtitle: 'Ce mois',
                ),
                _KpiData(
                  title: 'Résultat net',
                  value: amountFormatter.format(profit),
                  icon: Icons.account_balance_wallet_outlined,
                  color: profit > 0 ? Colors.green : Colors.red,
                  subtitle: 'Ce mois',
                ),
                _KpiData(
                  title: 'Factures en attente',
                  value: pendingInvoices.toString(),
                  icon: Icons.receipt_long_outlined,
                  color: Colors.orange,
                  subtitle: 'À encaisser',
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Actions rapides
            Card(
              elevation: 0,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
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
                        _ActionButton(
                          label: 'Journal',
                          icon: Icons.book_outlined,
                          onPressed: () =>
                              context.push(AppRoutePath.accountingJournal),
                        ),
                        _ActionButton(
                          label: 'Grand livre',
                          icon: Icons.account_balance_outlined,
                          onPressed: () =>
                              context.push(AppRoutePath.accountingLedger),
                        ),
                        _ActionButton(
                          label: 'Rapports',
                          icon: Icons.analytics_outlined,
                          onPressed: () =>
                              context.push(AppRoutePath.accountingReports),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Graphique simplifié (placeholder)
            Card(
              elevation: 0,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Évolution mensuelle',
                        style: Theme.of(context).textTheme.titleMedium),
                    const SizedBox(height: 16),
                    Container(
                      height: 200,
                      decoration: BoxDecoration(
                        color: Theme.of(context)
                            .colorScheme
                            .surfaceContainerHighest,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.bar_chart,
                              size: 48,
                              color: Theme.of(context)
                                  .colorScheme
                                  .onSurfaceVariant,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Graphique des revenus/dépenses',
                              style: Theme.of(context).textTheme.bodyMedium,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Dernières écritures
            Card(
              elevation: 0,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Dernières écritures',
                            style: Theme.of(context).textTheme.titleMedium),
                        TextButton(
                          onPressed: () =>
                              context.push(AppRoutePath.accountingJournal),
                          child: const Text('Voir tout'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    _EntryItem(
                      label: 'Vente - Facture #001',
                      debit: 1200.00,
                      credit: 0,
                      date: DateTime.now().subtract(const Duration(hours: 2)),
                    ),
                    const Divider(height: 24),
                    _EntryItem(
                      label: 'Achat - Fournitures',
                      debit: 0,
                      credit: 350.00,
                      date: DateTime.now().subtract(const Duration(hours: 5)),
                    ),
                    const Divider(height: 24),
                    _EntryItem(
                      label: 'Vente - Facture #002',
                      debit: 850.00,
                      credit: 0,
                      date: DateTime.now().subtract(const Duration(days: 1)),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _KpiData {
  const _KpiData({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
    required this.subtitle,
  });

  final String title;
  final String value;
  final IconData icon;
  final Color color;
  final String subtitle;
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
            childAspectRatio: 1.8,
          ),
          itemCount: cards.length,
          itemBuilder: (context, index) {
            final card = cards[index];
            return Card(
              elevation: 0,
              color: card.color.withValues(alpha: 0.1),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(card.icon, color: card.color, size: 32),
                    const SizedBox(height: 8),
                    Text(
                      card.value,
                      style:
                          Theme.of(context).textTheme.headlineSmall?.copyWith(
                                color: card.color,
                                fontWeight: FontWeight.bold,
                              ),
                    ),
                    Text(
                      card.title,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    Text(
                      card.subtitle,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color:
                                Theme.of(context).colorScheme.onSurfaceVariant,
                          ),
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

class _ActionButton extends StatelessWidget {
  const _ActionButton({
    required this.label,
    required this.icon,
    required this.onPressed,
  });

  final String label;
  final IconData icon;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton.icon(
      onPressed: onPressed,
      icon: Icon(icon),
      label: Text(label),
      style: OutlinedButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      ),
    );
  }
}

class _EntryItem extends StatelessWidget {
  const _EntryItem({
    required this.label,
    required this.debit,
    required this.credit,
    required this.date,
  });

  final String label;
  final double debit;
  final double credit;
  final DateTime date;

  @override
  Widget build(BuildContext context) {
    final dateFormatter = DateFormat('dd/MM/yyyy HH:mm');
    final amountFormatter = NumberFormat.currency(locale: 'fr_FR', symbol: '€');

    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: Theme.of(context).textTheme.titleSmall,
              ),
              Text(
                dateFormatter.format(date),
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            if (debit > 0)
              Text(
                amountFormatter.format(debit),
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: Colors.green,
                      fontWeight: FontWeight.bold,
                    ),
              ),
            if (credit > 0)
              Text(
                amountFormatter.format(credit),
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: Colors.red,
                      fontWeight: FontWeight.bold,
                    ),
              ),
          ],
        ),
      ],
    );
  }
}
