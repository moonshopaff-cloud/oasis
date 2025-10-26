import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:intl/intl.dart';

class BankingDashboardPage extends HookConsumerWidget {
  const BankingDashboardPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final amountFormatter = NumberFormat.currency(locale: 'fr_FR', symbol: '€');

    return Scaffold(
      appBar: AppBar(title: const Text('Banque')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {},
        icon: const Icon(Icons.sync),
        label: const Text('Synchroniser'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _KpiGrid(
            cards: [
              _KpiData(
                title: 'Solde total',
                value: amountFormatter.format(125430.75),
                icon: Icons.account_balance,
                color: Colors.blue,
                subtitle: 'Tous comptes',
              ),
              _KpiData(
                title: 'Entrées ce mois',
                value: amountFormatter.format(85600.00),
                icon: Icons.arrow_downward,
                color: Colors.green,
                subtitle: '+15% vs mois dernier',
              ),
              _KpiData(
                title: 'Sorties ce mois',
                value: amountFormatter.format(45320.50),
                icon: Icons.arrow_upward,
                color: Colors.red,
                subtitle: '+8% vs mois dernier',
              ),
              _KpiData(
                title: 'Transactions en attente',
                value: '12',
                icon: Icons.pending,
                color: Colors.orange,
                subtitle: 'À rapprocher',
              ),
            ],
          ),
          const SizedBox(height: 24),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Comptes bancaires',
                      style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 16),
                  _BankAccountCard(
                    name: 'Compte courant principal',
                    bank: 'Banque Nationale',
                    iban: 'FR76 1234 5678 9012 3456 7890 123',
                    balance: 85430.75,
                    amountFormatter: amountFormatter,
                    icon: Icons.account_balance_wallet,
                    color: Colors.blue,
                  ),
                  const SizedBox(height: 12),
                  _BankAccountCard(
                    name: 'Compte épargne entreprise',
                    bank: 'Banque Régionale',
                    iban: 'FR76 9876 5432 1098 7654 3210 987',
                    balance: 40000.00,
                    amountFormatter: amountFormatter,
                    icon: Icons.savings,
                    color: Colors.green,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Dernières transactions',
                      style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 16),
                  ...List.generate(
                    8,
                    (index) => _TransactionTile(
                      date: DateTime.now().subtract(Duration(days: index)),
                      label: _transactionLabel(index),
                      amount: _transactionAmount(index),
                      isCredit: index % 3 == 0,
                      amountFormatter: amountFormatter,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _transactionLabel(int index) {
    final labels = [
      'Paiement client ABC Corp',
      'Salaires équipe',
      'Loyer bureaux',
      'Virement fournisseur XYZ',
      'Facture client DEF SA',
      'Achat fournitures',
      'Remboursement TVA',
      'Prélèvement assurance'
    ];
    return labels[index % labels.length];
  }

  double _transactionAmount(int index) {
    final amounts = [
      15000.00,
      -25000.00,
      -8000.00,
      -2500.00,
      8500.00,
      -1234.50,
      4500.00,
      -890.00
    ];
    return amounts[index % amounts.length];
  }
}

class _KpiGrid extends StatelessWidget {
  const _KpiGrid({required this.cards});
  final List<_KpiData> cards;

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 4,
        childAspectRatio: 1.5,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
      ),
      itemCount: cards.length,
      itemBuilder: (context, index) => _KpiCard(data: cards[index]),
    );
  }
}

class _KpiCard extends StatelessWidget {
  const _KpiCard({required this.data});
  final _KpiData data;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(data.icon, color: data.color),
                const Spacer(),
              ],
            ),
            const SizedBox(height: 8),
            Text(data.value,
                style: Theme.of(context)
                    .textTheme
                    .headlineSmall
                    ?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            Text(data.title, style: Theme.of(context).textTheme.bodyMedium),
            if (data.subtitle != null) ...[
              const SizedBox(height: 4),
              Text(data.subtitle!,
                  style: Theme.of(context)
                      .textTheme
                      .bodySmall
                      ?.copyWith(color: Colors.grey)),
            ],
          ],
        ),
      ),
    );
  }
}

class _KpiData {
  final String title;
  final String value;
  final IconData icon;
  final Color color;
  final String? subtitle;

  _KpiData({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
    this.subtitle,
  });
}

class _BankAccountCard extends StatelessWidget {
  const _BankAccountCard({
    required this.name,
    required this.bank,
    required this.iban,
    required this.balance,
    required this.amountFormatter,
    required this.icon,
    required this.color,
  });

  final String name;
  final String bank;
  final String iban;
  final double balance;
  final NumberFormat amountFormatter;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Card(
      color: color.withValues(alpha: 0.1),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            CircleAvatar(
              radius: 24,
              backgroundColor: color.withValues(alpha: 0.2),
              child: Icon(icon, color: color),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(name,
                      style: Theme.of(context)
                          .textTheme
                          .titleMedium
                          ?.copyWith(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                  Text(bank, style: Theme.of(context).textTheme.bodySmall),
                  const SizedBox(height: 4),
                  Text(iban,
                      style: Theme.of(context)
                          .textTheme
                          .bodySmall
                          ?.copyWith(fontFamily: 'monospace')),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  amountFormatter.format(balance),
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        color: color,
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 8),
                FilledButton.tonalIcon(
                  onPressed: () {},
                  icon: const Icon(Icons.arrow_forward),
                  label: const Text('Voir détails'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _TransactionTile extends StatelessWidget {
  const _TransactionTile({
    required this.date,
    required this.label,
    required this.amount,
    required this.isCredit,
    required this.amountFormatter,
  });

  final DateTime date;
  final String label;
  final double amount;
  final bool isCredit;
  final NumberFormat amountFormatter;

  @override
  Widget build(BuildContext context) {
    final dateFormatter = DateFormat('dd/MM/yyyy');
    return ListTile(
      leading: CircleAvatar(
        backgroundColor:
            (isCredit ? Colors.green : Colors.red).withValues(alpha: 0.2),
        child: Icon(
          isCredit ? Icons.arrow_downward : Icons.arrow_upward,
          color: isCredit ? Colors.green : Colors.red,
        ),
      ),
      title: Text(label),
      subtitle: Text(dateFormatter.format(date)),
      trailing: Text(
        amountFormatter.format(amount.abs()),
        style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: isCredit ? Colors.green : Colors.red,
              fontWeight: FontWeight.bold,
            ),
      ),
    );
  }
}
