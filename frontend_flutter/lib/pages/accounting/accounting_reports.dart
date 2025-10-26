import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:intl/intl.dart';

/// Rapports comptables (Bilan, Compte de résultat, etc.)
class AccountingReportsPage extends HookConsumerWidget {
  const AccountingReportsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedReport = useState<ReportType>(ReportType.balanceSheet);
    final selectedPeriod = useState<ReportPeriod>(ReportPeriod.month);
    final amountFormatter = useMemoized(
      () => NumberFormat.currency(locale: 'fr_FR', symbol: '€'),
      const [],
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Rapports comptables'),
        actions: [
          IconButton(
            icon: const Icon(Icons.download_outlined),
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Export en cours...')),
              );
            },
            tooltip: 'Exporter',
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          // Sélection du rapport
          Card(
            elevation: 0,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Type de rapport',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 16),
                  SegmentedButton<ReportType>(
                    segments: const [
                      ButtonSegment(
                        value: ReportType.balanceSheet,
                        label: Text('Bilan'),
                        icon: Icon(Icons.account_balance_outlined),
                      ),
                      ButtonSegment(
                        value: ReportType.incomeStatement,
                        label: Text('Compte de résultat'),
                        icon: Icon(Icons.analytics_outlined),
                      ),
                    ],
                    selected: {selectedReport.value},
                    onSelectionChanged: (Set<ReportType> newSelection) {
                      selectedReport.value = newSelection.first;
                    },
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Période',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 16),
                  Wrap(
                    spacing: 8,
                    children: [
                      FilterChip(
                        label: const Text('Mois en cours'),
                        selected: selectedPeriod.value == ReportPeriod.month,
                        onSelected: (selected) {
                          if (selected)
                            selectedPeriod.value = ReportPeriod.month;
                        },
                      ),
                      FilterChip(
                        label: const Text('Trimestre'),
                        selected: selectedPeriod.value == ReportPeriod.quarter,
                        onSelected: (selected) {
                          if (selected)
                            selectedPeriod.value = ReportPeriod.quarter;
                        },
                      ),
                      FilterChip(
                        label: const Text('Année'),
                        selected: selectedPeriod.value == ReportPeriod.year,
                        onSelected: (selected) {
                          if (selected)
                            selectedPeriod.value = ReportPeriod.year;
                        },
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),

          // Affichage du rapport sélectionné
          if (selectedReport.value == ReportType.balanceSheet)
            _BalanceSheetReport(amountFormatter: amountFormatter)
          else
            _IncomeStatementReport(amountFormatter: amountFormatter),
        ],
      ),
    );
  }
}

class _BalanceSheetReport extends StatelessWidget {
  const _BalanceSheetReport({required this.amountFormatter});

  final NumberFormat amountFormatter;

  @override
  Widget build(BuildContext context) {
    // Données simulées - Bilan
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'BILAN',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 24),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Actif
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'ACTIF',
                        style:
                            Theme.of(context).textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                      ),
                      const Divider(),
                      _ReportLine(
                        label: 'Immobilisations',
                        value: amountFormatter.format(50000),
                      ),
                      _ReportLine(
                        label: 'Stocks',
                        value: amountFormatter.format(25000),
                      ),
                      _ReportLine(
                        label: 'Créances clients',
                        value: amountFormatter.format(13000),
                      ),
                      _ReportLine(
                        label: 'Trésorerie',
                        value: amountFormatter.format(33000),
                      ),
                      const Divider(),
                      _ReportLine(
                        label: 'TOTAL ACTIF',
                        value: amountFormatter.format(121000),
                        isBold: true,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 24),
                // Passif
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'PASSIF',
                        style:
                            Theme.of(context).textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                      ),
                      const Divider(),
                      _ReportLine(
                        label: 'Capitaux propres',
                        value: amountFormatter.format(80000),
                      ),
                      _ReportLine(
                        label: 'Résultat de l\'exercice',
                        value: amountFormatter.format(15000),
                      ),
                      _ReportLine(
                        label: 'Dettes fournisseurs',
                        value: amountFormatter.format(18000),
                      ),
                      _ReportLine(
                        label: 'Dettes fiscales',
                        value: amountFormatter.format(8000),
                      ),
                      const Divider(),
                      _ReportLine(
                        label: 'TOTAL PASSIF',
                        value: amountFormatter.format(121000),
                        isBold: true,
                      ),
                    ],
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

class _IncomeStatementReport extends StatelessWidget {
  const _IncomeStatementReport({required this.amountFormatter});

  final NumberFormat amountFormatter;

  @override
  Widget build(BuildContext context) {
    // Données simulées - Compte de résultat
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'COMPTE DE RÉSULTAT',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 24),
            Text(
              'PRODUITS',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: Colors.green,
                  ),
            ),
            const Divider(),
            _ReportLine(
              label: 'Ventes de marchandises',
              value: amountFormatter.format(125000),
            ),
            _ReportLine(
              label: 'Prestations de services',
              value: amountFormatter.format(0),
            ),
            const Divider(),
            _ReportLine(
              label: 'Total produits',
              value: amountFormatter.format(125000),
              isBold: true,
              color: Colors.green,
            ),
            const SizedBox(height: 24),
            Text(
              'CHARGES',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: Colors.red,
                  ),
            ),
            const Divider(),
            _ReportLine(
              label: 'Achats de marchandises',
              value: amountFormatter.format(78500),
            ),
            _ReportLine(
              label: 'Charges de personnel',
              value: amountFormatter.format(20000),
            ),
            _ReportLine(
              label: 'Charges externes',
              value: amountFormatter.format(8000),
            ),
            _ReportLine(
              label: 'Impôts et taxes',
              value: amountFormatter.format(3500),
            ),
            const Divider(),
            _ReportLine(
              label: 'Total charges',
              value: amountFormatter.format(110000),
              isBold: true,
              color: Colors.red,
            ),
            const SizedBox(height: 24),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primaryContainer,
                borderRadius: BorderRadius.circular(12),
              ),
              child: _ReportLine(
                label: 'RÉSULTAT NET',
                value: amountFormatter.format(15000),
                isBold: true,
                color: Theme.of(context).colorScheme.onPrimaryContainer,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ReportLine extends StatelessWidget {
  const _ReportLine({
    required this.label,
    required this.value,
    this.isBold = false,
    this.color,
  });

  final String label;
  final String value;
  final bool isBold;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(
              label,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontWeight: isBold ? FontWeight.bold : null,
                    color: color,
                  ),
            ),
          ),
          Text(
            value,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: isBold ? FontWeight.bold : null,
                  color: color,
                ),
          ),
        ],
      ),
    );
  }
}

enum ReportType {
  balanceSheet,
  incomeStatement,
}

enum ReportPeriod {
  month,
  quarter,
  year,
}
