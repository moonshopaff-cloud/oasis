import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:intl/intl.dart';

class BankingReconciliationPage extends HookConsumerWidget {
  const BankingReconciliationPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final amountFormatter = NumberFormat.currency(locale: 'fr_FR', symbol: '€');
    final selectedAccount = useState<String>('Compte courant principal');

    return Scaffold(
      appBar: AppBar(
        title: const Text('Rapprochement bancaire'),
        actions: [
          FilledButton.icon(
            onPressed: () {},
            icon: const Icon(Icons.check),
            label: const Text('Valider le rapprochement'),
          ),
          const SizedBox(width: 16),
        ],
      ),
      body: Row(
        children: [
          // Left panel - Account info and stats
          SizedBox(
            width: 350,
            child: Card(
              margin: const EdgeInsets.all(16),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Compte sélectionné',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 16),
                    DropdownButtonFormField<String>(
                      value: selectedAccount.value,
                      decoration: const InputDecoration(
                        border: OutlineInputBorder(),
                      ),
                      items: [
                        'Compte courant principal',
                        'Compte épargne',
                        'Compte pro TPE'
                      ]
                          .map((account) => DropdownMenuItem(
                              value: account, child: Text(account)))
                          .toList(),
                      onChanged: (value) {
                        if (value != null) selectedAccount.value = value;
                      },
                    ),
                    const Divider(height: 32),
                    _StatRow(
                      label: 'Solde comptable',
                      value: amountFormatter.format(85430.75),
                      color: Colors.blue,
                    ),
                    const SizedBox(height: 12),
                    _StatRow(
                      label: 'Solde bancaire',
                      value: amountFormatter.format(85000.00),
                      color: Colors.green,
                    ),
                    const SizedBox(height: 12),
                    _StatRow(
                      label: 'Écart',
                      value: amountFormatter.format(430.75),
                      color: Colors.orange,
                    ),
                    const Divider(height: 32),
                    Text(
                      'Statistiques',
                      style: Theme.of(context).textTheme.titleSmall,
                    ),
                    const SizedBox(height: 16),
                    _StatRow(
                      label: 'Transactions rapprochées',
                      value: '145',
                      color: Colors.green,
                    ),
                    const SizedBox(height: 8),
                    _StatRow(
                      label: 'Transactions en attente',
                      value: '12',
                      color: Colors.orange,
                    ),
                    const SizedBox(height: 8),
                    _StatRow(
                      label: 'Taux de rapprochement',
                      value: '92.4%',
                      color: Colors.blue,
                    ),
                    const Spacer(),
                    const Divider(),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: () {},
                        icon: const Icon(Icons.upload_file),
                        label: const Text('Importer relevé bancaire'),
                      ),
                    ),
                    const SizedBox(height: 8),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: () {},
                        icon: const Icon(Icons.auto_awesome),
                        label: const Text('Rapprochement auto'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          // Right panel - Transactions
          Expanded(
            child: Column(
              children: [
                Card(
                  margin: const EdgeInsets.only(top: 16, right: 16, bottom: 8),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Transactions non rapprochées',
                                  style:
                                      Theme.of(context).textTheme.titleMedium),
                              const SizedBox(height: 4),
                              Text(
                                'Faites glisser les transactions pour les rapprocher',
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ),
                        FilterChip(
                          label: const Text('Tout sélectionner'),
                          onSelected: (selected) {},
                        ),
                      ],
                    ),
                  ),
                ),
                Expanded(
                  child: Card(
                    margin: const EdgeInsets.only(right: 16, bottom: 16),
                    child: ListView.separated(
                      padding: const EdgeInsets.all(16),
                      itemCount: 12,
                      separatorBuilder: (_, __) => const Divider(),
                      itemBuilder: (context, index) {
                        return _ReconciliationTransactionTile(
                          date: DateTime.now().subtract(Duration(days: index)),
                          label: 'Transaction ${index + 1}',
                          reference: 'REF-${index + 1}',
                          amount: 500 + (index * 123.45),
                          isCredit: index % 3 == 0,
                          amountFormatter: amountFormatter,
                          onReconcile: () {},
                        );
                      },
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StatRow extends StatelessWidget {
  const _StatRow({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: Theme.of(context).textTheme.bodyMedium),
        Text(
          value,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: color,
                fontWeight: FontWeight.bold,
              ),
        ),
      ],
    );
  }
}

class _ReconciliationTransactionTile extends StatelessWidget {
  const _ReconciliationTransactionTile({
    required this.date,
    required this.label,
    required this.reference,
    required this.amount,
    required this.isCredit,
    required this.amountFormatter,
    required this.onReconcile,
  });

  final DateTime date;
  final String label;
  final String reference;
  final double amount;
  final bool isCredit;
  final NumberFormat amountFormatter;
  final VoidCallback onReconcile;

  @override
  Widget build(BuildContext context) {
    final dateFormatter = DateFormat('dd/MM/yyyy');

    return Card(
      color: Theme.of(context).colorScheme.surfaceContainerHighest,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            Checkbox(
              value: false,
              onChanged: (value) {},
            ),
            const SizedBox(width: 12),
            CircleAvatar(
              radius: 20,
              backgroundColor:
                  (isCredit ? Colors.green : Colors.red).withValues(alpha: 0.2),
              child: Icon(
                isCredit ? Icons.arrow_downward : Icons.arrow_upward,
                color: isCredit ? Colors.green : Colors.red,
                size: 20,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              flex: 2,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: Theme.of(context)
                        .textTheme
                        .titleSmall
                        ?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    reference,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
            Expanded(
              child: Text(
                dateFormatter.format(date),
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ),
            Expanded(
              child: Text(
                amountFormatter.format(amount),
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: isCredit ? Colors.green : Colors.red,
                      fontWeight: FontWeight.bold,
                    ),
              ),
            ),
            FilledButton.tonalIcon(
              onPressed: onReconcile,
              icon: const Icon(Icons.check),
              label: const Text('Rapprocher'),
            ),
          ],
        ),
      ),
    );
  }
}
