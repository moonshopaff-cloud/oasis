import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

class PaymentsHistoryPage extends ConsumerWidget {
  const PaymentsHistoryPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);

    // Mock payments data
    final payments = _generateMockPayments();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Historique des paiements'),
        actions: [
          IconButton(
            icon: const Icon(Icons.filter_list),
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Filtres à venir...')),
              );
            },
            tooltip: 'Filtrer',
          ),
        ],
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(24),
        itemCount: payments.length,
        itemBuilder: (context, index) {
          final payment = payments[index];
          return _PaymentCard(
            transactionId: payment['transactionId'] as String,
            date: payment['date'] as DateTime,
            amount: payment['amount'] as double,
            status: payment['status'] as String,
            method: payment['method'] as String,
            description: payment['description'] as String,
          );
        },
      ),
    );
  }

  List<Map<String, dynamic>> _generateMockPayments() {
    return List.generate(15, (index) {
      final date = DateTime.now().subtract(Duration(days: index * 30));
      final statuses = ['success', 'success', 'success', 'pending', 'failed'];
      final status = statuses[index % statuses.length];

      return {
        'transactionId': 'TXN-${(10000 + index).toString()}',
        'date': date,
        'amount': 149.00,
        'status': status,
        'method': index % 2 == 0 ? 'Visa •••• 1234' : 'SEPA •••• 4567',
        'description':
            'Abonnement Oasis - ${DateFormat('MMMM yyyy', 'fr_FR').format(date)}',
      };
    });
  }
}

class _PaymentCard extends StatelessWidget {
  const _PaymentCard({
    required this.transactionId,
    required this.date,
    required this.amount,
    required this.status,
    required this.method,
    required this.description,
  });

  final String transactionId;
  final DateTime date;
  final double amount;
  final String status;
  final String method;
  final String description;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final dateFormatter = DateFormat('dd MMM yyyy HH:mm', 'fr_FR');

    Color statusColor;
    IconData statusIcon;
    String statusLabel;

    switch (status) {
      case 'success':
        statusColor = colorScheme.primary;
        statusIcon = Icons.check_circle;
        statusLabel = 'Réussi';
        break;
      case 'pending':
        statusColor = colorScheme.tertiary;
        statusIcon = Icons.schedule;
        statusLabel = 'En attente';
        break;
      case 'failed':
        statusColor = colorScheme.error;
        statusIcon = Icons.error;
        statusLabel = 'Échoué';
        break;
      default:
        statusColor = colorScheme.outline;
        statusIcon = Icons.help;
        statusLabel = 'Inconnu';
    }

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: statusColor.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(statusIcon, color: statusColor),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        description,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        dateFormatter.format(date),
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      '${amount.toStringAsFixed(2)} €',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: statusColor.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        statusLabel,
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: statusColor,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 12),
            const Divider(),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.credit_card,
                      size: 16,
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      method,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
                Text(
                  'ID: $transactionId',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                    fontFamily: 'monospace',
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
