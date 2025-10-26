import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

class InvoicesHistoryPage extends ConsumerWidget {
  const InvoicesHistoryPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);

    // Mock data - à remplacer par un vrai provider
    final invoices = _generateMockInvoices();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Historique des factures'),
        actions: [
          IconButton(
            icon: const Icon(Icons.download),
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Téléchargement de toutes les factures...'),
                ),
              );
            },
            tooltip: 'Télécharger tout',
          ),
        ],
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(24),
        itemCount: invoices.length,
        itemBuilder: (context, index) {
          final invoice = invoices[index];
          return _InvoiceCard(
            invoiceNumber: invoice['number'] as String,
            date: invoice['date'] as DateTime,
            amount: invoice['amount'] as double,
            status: invoice['status'] as String,
            onDownload: () {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Téléchargement facture ${invoice['number']}'),
                ),
              );
            },
            onView: () {
              // Navigation vers détail facture
            },
          );
        },
      ),
    );
  }

  List<Map<String, dynamic>> _generateMockInvoices() {
    return List.generate(12, (index) {
      final date = DateTime.now().subtract(Duration(days: index * 30));
      return {
        'number': 'INV-2024-${(1000 + index).toString().padLeft(4, '0')}',
        'date': date,
        'amount': 149.00,
        'status': index == 0 ? 'pending' : 'paid',
      };
    });
  }
}

class _InvoiceCard extends StatelessWidget {
  const _InvoiceCard({
    required this.invoiceNumber,
    required this.date,
    required this.amount,
    required this.status,
    this.onDownload,
    this.onView,
  });

  final String invoiceNumber;
  final DateTime date;
  final double amount;
  final String status;
  final VoidCallback? onDownload;
  final VoidCallback? onView;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isPaid = status == 'paid';
    final statusColor = isPaid ? colorScheme.primary : colorScheme.tertiary;
    final statusLabel = isPaid ? 'Payée' : 'En attente';
    final dateFormatter = DateFormat('dd MMMM yyyy', 'fr_FR');

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: statusColor.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                isPaid ? Icons.check_circle : Icons.schedule,
                color: statusColor,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    invoiceNumber,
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
                    borderRadius: BorderRadius.circular(8),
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
            const SizedBox(width: 8),
            PopupMenuButton(
              itemBuilder: (context) => [
                const PopupMenuItem(
                  value: 'view',
                  child: Row(
                    children: [
                      Icon(Icons.visibility),
                      SizedBox(width: 12),
                      Text('Voir'),
                    ],
                  ),
                ),
                const PopupMenuItem(
                  value: 'download',
                  child: Row(
                    children: [
                      Icon(Icons.download),
                      SizedBox(width: 12),
                      Text('Télécharger PDF'),
                    ],
                  ),
                ),
              ],
              onSelected: (value) {
                if (value == 'view') {
                  onView?.call();
                } else if (value == 'download') {
                  onDownload?.call();
                }
              },
            ),
          ],
        ),
      ),
    );
  }
}
