import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:intl/intl.dart';

class BankingAccountsPage extends HookConsumerWidget {
  const BankingAccountsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final amountFormatter = NumberFormat.currency(locale: 'fr_FR', symbol: '€');

    return Scaffold(
      appBar: AppBar(title: const Text('Comptes bancaires')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {},
        icon: const Icon(Icons.add),
        label: const Text('Ajouter un compte'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _AccountCard(
            name: 'Compte courant principal',
            bank: 'Banque Nationale',
            type: 'Compte courant',
            iban: 'FR76 1234 5678 9012 3456 7890 123',
            bic: 'BNPAFRPPXXX',
            balance: 85430.75,
            lastSync: DateTime.now().subtract(const Duration(hours: 2)),
            amountFormatter: amountFormatter,
            color: Colors.blue,
            icon: Icons.account_balance_wallet,
          ),
          const SizedBox(height: 16),
          _AccountCard(
            name: 'Compte épargne entreprise',
            bank: 'Banque Régionale',
            type: 'Compte épargne',
            iban: 'FR76 9876 5432 1098 7654 3210 987',
            bic: 'SOGEFRPPXXX',
            balance: 40000.00,
            lastSync: DateTime.now().subtract(const Duration(days: 1)),
            amountFormatter: amountFormatter,
            color: Colors.green,
            icon: Icons.savings,
          ),
          const SizedBox(height: 16),
          _AccountCard(
            name: 'Compte pro TPE',
            bank: 'Crédit Mutuel',
            type: 'Compte professionnel',
            iban: 'FR76 1111 2222 3333 4444 5555 666',
            bic: 'CMCIFRPPXXX',
            balance: 12500.00,
            lastSync: DateTime.now().subtract(const Duration(hours: 6)),
            amountFormatter: amountFormatter,
            color: Colors.purple,
            icon: Icons.business,
          ),
          const SizedBox(height: 16),
          _AccountCard(
            name: 'Compte réserve',
            bank: 'La Banque Postale',
            type: 'Compte de réserve',
            iban: 'FR76 7777 8888 9999 0000 1111 222',
            bic: 'PSSTFRPPXXX',
            balance: 25000.00,
            lastSync: DateTime.now().subtract(const Duration(days: 3)),
            amountFormatter: amountFormatter,
            color: Colors.orange,
            icon: Icons.account_balance,
          ),
        ],
      ),
    );
  }
}

class _AccountCard extends StatelessWidget {
  const _AccountCard({
    required this.name,
    required this.bank,
    required this.type,
    required this.iban,
    required this.bic,
    required this.balance,
    required this.lastSync,
    required this.amountFormatter,
    required this.color,
    required this.icon,
  });

  final String name;
  final String bank;
  final String type;
  final String iban;
  final String bic;
  final double balance;
  final DateTime lastSync;
  final NumberFormat amountFormatter;
  final Color color;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final dateFormatter = DateFormat('dd/MM/yyyy HH:mm');

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 28,
                  backgroundColor: color.withValues(alpha: 0.2),
                  child: Icon(icon, color: color, size: 32),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        name,
                        style: Theme.of(context)
                            .textTheme
                            .titleLarge
                            ?.copyWith(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 4),
                      Text(bank, style: Theme.of(context).textTheme.bodyMedium),
                      const SizedBox(height: 2),
                      Chip(
                        label: Text(type),
                        visualDensity: VisualDensity.compact,
                        backgroundColor: color.withValues(alpha: 0.2),
                        labelStyle: TextStyle(color: color, fontSize: 12),
                      ),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      'Solde',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    Text(
                      amountFormatter.format(balance),
                      style:
                          Theme.of(context).textTheme.headlineMedium?.copyWith(
                                color: color,
                                fontWeight: FontWeight.bold,
                              ),
                    ),
                  ],
                ),
              ],
            ),
            const Divider(height: 32),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'IBAN',
                        style: Theme.of(context)
                            .textTheme
                            .labelSmall
                            ?.copyWith(color: Colors.grey),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        iban,
                        style: Theme.of(context)
                            .textTheme
                            .bodyMedium
                            ?.copyWith(fontFamily: 'monospace'),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 24),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'BIC',
                      style: Theme.of(context)
                          .textTheme
                          .labelSmall
                          ?.copyWith(color: Colors.grey),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      bic,
                      style: Theme.of(context)
                          .textTheme
                          .bodyMedium
                          ?.copyWith(fontFamily: 'monospace'),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Icon(Icons.sync, size: 16, color: Colors.grey),
                const SizedBox(width: 8),
                Text(
                  'Dernière synchro: ${dateFormatter.format(lastSync)}',
                  style: Theme.of(context)
                      .textTheme
                      .bodySmall
                      ?.copyWith(color: Colors.grey),
                ),
                const Spacer(),
                FilledButton.tonalIcon(
                  onPressed: () {},
                  icon: const Icon(Icons.sync),
                  label: const Text('Synchroniser'),
                ),
                const SizedBox(width: 8),
                FilledButton.icon(
                  onPressed: () {},
                  icon: const Icon(Icons.history),
                  label: const Text('Transactions'),
                ),
                const SizedBox(width: 8),
                IconButton(
                  icon: const Icon(Icons.edit),
                  onPressed: () {},
                  tooltip: 'Modifier',
                ),
                IconButton(
                  icon: const Icon(Icons.delete),
                  onPressed: () {},
                  tooltip: 'Supprimer',
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
