import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:intl/intl.dart';

/// Grand livre - Regroupement des écritures par compte
class AccountingLedgerPage extends HookConsumerWidget {
  const AccountingLedgerPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final searchQuery = useState('');
    final amountFormatter = useMemoized(
      () => NumberFormat.currency(locale: 'fr_FR', symbol: '€'),
      const [],
    );

    // Données simulées - Comptes du plan comptable
    final accounts = [
      _AccountData(
        number: '411',
        name: 'Clients',
        debit: 45000.00,
        credit: 32000.00,
      ),
      _AccountData(
        number: '401',
        name: 'Fournisseurs',
        debit: 12000.00,
        credit: 18500.00,
      ),
      _AccountData(
        number: '512',
        name: 'Banque',
        debit: 89000.00,
        credit: 56000.00,
      ),
      _AccountData(
        number: '707',
        name: 'Ventes de marchandises',
        debit: 0,
        credit: 125000.00,
      ),
      _AccountData(
        number: '607',
        name: 'Achats de marchandises',
        debit: 78500.00,
        credit: 0,
      ),
      _AccountData(
        number: '44571',
        name: 'TVA collectée',
        debit: 0,
        credit: 25000.00,
      ),
      _AccountData(
        number: '44566',
        name: 'TVA déductible',
        debit: 15700.00,
        credit: 0,
      ),
    ];

    final filteredAccounts = accounts.where((account) {
      if (searchQuery.value.isEmpty) return true;
      final query = searchQuery.value.toLowerCase();
      return account.number.contains(query) ||
          account.name.toLowerCase().contains(query);
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Grand livre'),
      ),
      body: Column(
        children: [
          // Barre de recherche
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.search),
                hintText: 'Rechercher un compte...',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onChanged: (value) => searchQuery.value = value,
            ),
          ),

          // Liste des comptes
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: filteredAccounts.length,
              itemBuilder: (context, index) {
                final account = filteredAccounts[index];
                final balance = account.debit - account.credit;

                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                    side: BorderSide(
                      color: Theme.of(context).colorScheme.outlineVariant,
                    ),
                  ),
                  child: ExpansionTile(
                    leading: CircleAvatar(
                      backgroundColor: balance > 0
                          ? Colors.green.withValues(alpha: 0.1)
                          : Colors.red.withValues(alpha: 0.1),
                      child: Icon(
                        Icons.account_balance_outlined,
                        color: balance > 0 ? Colors.green : Colors.red,
                      ),
                    ),
                    title: Text(
                      '${account.number} - ${account.name}',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    subtitle: Row(
                      children: [
                        Text('Débit: ${amountFormatter.format(account.debit)}'),
                        const SizedBox(width: 16),
                        Text(
                            'Crédit: ${amountFormatter.format(account.credit)}'),
                      ],
                    ),
                    trailing: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          amountFormatter.format(balance.abs()),
                          style: Theme.of(context)
                              .textTheme
                              .titleLarge
                              ?.copyWith(
                                color: balance > 0 ? Colors.green : Colors.red,
                                fontWeight: FontWeight.bold,
                              ),
                        ),
                        Text(
                          balance > 0 ? 'Débiteur' : 'Créditeur',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Détails du compte',
                              style: Theme.of(context).textTheme.titleSmall,
                            ),
                            const SizedBox(height: 8),
                            _DetailRow(
                                label: 'Total débit',
                                value: amountFormatter.format(account.debit)),
                            _DetailRow(
                                label: 'Total crédit',
                                value: amountFormatter.format(account.credit)),
                            const Divider(height: 24),
                            _DetailRow(
                              label: 'Solde',
                              value: amountFormatter.format(balance.abs()),
                              color: balance > 0 ? Colors.green : Colors.red,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _AccountData {
  const _AccountData({
    required this.number,
    required this.name,
    required this.debit,
    required this.credit,
  });

  final String number;
  final String name;
  final double debit;
  final double credit;
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({
    required this.label,
    required this.value,
    this.color,
  });

  final String label;
  final String value;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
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
      ),
    );
  }
}
