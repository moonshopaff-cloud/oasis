import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:oasis/router/app_routes.dart';

/// Dashboard POS avec statistiques du jour
class PosDashboardPage extends HookConsumerWidget {
  const PosDashboardPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final amountFormatter = useMemoized(
      () => NumberFormat.currency(locale: 'fr_FR', symbol: 'EUR '),
      const [],
    );
    final dateFormatter = useMemoized(
      () => DateFormat('dd/MM/yyyy'),
      const [],
    );

    // Données simulées pour la démo - à remplacer par de vraies données
    final todaySales = 1245.50;
    final todayTransactions = 23;
    final averageTicket = todaySales / todayTransactions;
    final cashAmount = 450.00;
    final cardAmount = 795.50;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Point de Vente'),
        actions: [
          FilledButton.icon(
            onPressed: () => context.push(AppRoutePath.posCart),
            icon: const Icon(Icons.shopping_cart_outlined),
            label: const Text('Nouvelle vente'),
          ),
          const SizedBox(width: 16),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          // Rafraîchir les données
          await Future<void>.delayed(const Duration(milliseconds: 200));
        },
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            // En-tête avec la date
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Ventes du ${dateFormatter.format(DateTime.now())}',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                IconButton(
                  icon: const Icon(Icons.history),
                  onPressed: () => context.push(AppRoutePath.posHistory),
                  tooltip: 'Historique des ventes',
                ),
              ],
            ),
            const SizedBox(height: 24),

            // KPIs de la journée
            _KpiGrid(
              cards: [
                _KpiData(
                  title: 'CA du jour',
                  value: amountFormatter.format(todaySales),
                  icon: Icons.euro_outlined,
                  color: Colors.green,
                ),
                _KpiData(
                  title: 'Transactions',
                  value: todayTransactions.toString(),
                  icon: Icons.receipt_outlined,
                  color: Colors.blue,
                ),
                _KpiData(
                  title: 'Ticket moyen',
                  value: amountFormatter.format(averageTicket),
                  icon: Icons.analytics_outlined,
                  color: Colors.orange,
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Répartition paiements
            Card(
              elevation: 0,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Répartition des paiements',
                        style: Theme.of(context).textTheme.titleMedium),
                    const SizedBox(height: 16),
                    ListTile(
                      leading: const Icon(Icons.payments_outlined),
                      title: const Text('Espèces'),
                      trailing: Text(
                        amountFormatter.format(cashAmount),
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ),
                    ListTile(
                      leading: const Icon(Icons.credit_card_outlined),
                      title: const Text('Carte bancaire'),
                      trailing: Text(
                        amountFormatter.format(cardAmount),
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Dernières transactions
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
                        Text('Dernières transactions',
                            style: Theme.of(context).textTheme.titleMedium),
                        TextButton(
                          onPressed: () =>
                              context.push(AppRoutePath.posHistory),
                          child: const Text('Voir tout'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    _TransactionItem(
                      time: '14:32',
                      amount: 45.50,
                      paymentMethod: 'Carte',
                      formatter: amountFormatter,
                    ),
                    _TransactionItem(
                      time: '14:15',
                      amount: 23.80,
                      paymentMethod: 'Espèces',
                      formatter: amountFormatter,
                    ),
                    _TransactionItem(
                      time: '13:58',
                      amount: 67.20,
                      paymentMethod: 'Carte',
                      formatter: amountFormatter,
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
  });

  final String title;
  final String value;
  final IconData icon;
  final Color color;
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
            isWide ? 3 : (constraints.maxWidth >= 600 ? 2 : 1);

        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: crossAxisCount,
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
            childAspectRatio: 2,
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
                    Row(
                      children: [
                        Icon(card.icon, color: card.color),
                        const SizedBox(width: 8),
                        Text(
                          card.title,
                          style: Theme.of(context).textTheme.titleSmall,
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      card.value,
                      style:
                          Theme.of(context).textTheme.headlineMedium?.copyWith(
                                color: card.color,
                                fontWeight: FontWeight.bold,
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

class _TransactionItem extends StatelessWidget {
  const _TransactionItem({
    required this.time,
    required this.amount,
    required this.paymentMethod,
    required this.formatter,
  });

  final String time;
  final double amount;
  final String paymentMethod;
  final NumberFormat formatter;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: CircleAvatar(
        child: Text(time.split(':')[0]),
      ),
      title: Text(formatter.format(amount)),
      subtitle: Text('$time - $paymentMethod'),
      trailing: const Icon(Icons.chevron_right),
    );
  }
}
