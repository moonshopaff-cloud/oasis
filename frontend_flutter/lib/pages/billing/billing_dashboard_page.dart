import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:oasis/router/app_routes.dart';

class BillingDashboardPage extends ConsumerWidget {
  const BillingDashboardPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Facturation & Abonnement'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Vue d\'ensemble de la facturation',
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 24),

            // Quick stats
            Wrap(
              spacing: 16,
              runSpacing: 16,
              children: [
                _QuickStatCard(
                  icon: Icons.credit_card,
                  label: 'Prochain paiement',
                  value: '15 Nov 2024',
                  color: colorScheme.primary,
                  onTap: () => context.go(AppRoutePath.billingSubscription),
                ),
                _QuickStatCard(
                  icon: Icons.euro,
                  label: 'Montant mensuel',
                  value: '149,00 €',
                  color: colorScheme.tertiary,
                  onTap: () => context.go(AppRoutePath.billingSubscription),
                ),
                _QuickStatCard(
                  icon: Icons.receipt_long,
                  label: 'Factures',
                  value: '12 factures',
                  color: colorScheme.secondary,
                  onTap: () => context.go(AppRoutePath.billingInvoices),
                ),
              ],
            ),

            const SizedBox(height: 32),

            // Action cards
            _ActionCard(
              icon: Icons.workspace_premium,
              title: 'Mon abonnement',
              subtitle: 'Gérer votre plan et vos modules actifs',
              color: colorScheme.primaryContainer,
              onTap: () => context.go(AppRoutePath.billingSubscription),
            ),
            const SizedBox(height: 16),
            _ActionCard(
              icon: Icons.receipt_long_outlined,
              title: 'Historique des factures',
              subtitle: 'Consulter et télécharger vos factures',
              color: colorScheme.secondaryContainer,
              onTap: () => context.go(AppRoutePath.billingInvoices),
            ),
            const SizedBox(height: 16),
            _ActionCard(
              icon: Icons.payment,
              title: 'Moyens de paiement',
              subtitle: 'Gérer vos cartes bancaires et méthodes SEPA',
              color: colorScheme.tertiaryContainer,
              onTap: () => context.go(AppRoutePath.billingPaymentMethods),
            ),
            const SizedBox(height: 16),
            _ActionCard(
              icon: Icons.history,
              title: 'Historique des paiements',
              subtitle: 'Voir toutes vos transactions',
              color: colorScheme.surfaceContainerHighest,
              onTap: () => context.go(AppRoutePath.billingPayments),
            ),
          ],
        ),
      ),
    );
  }
}

class _QuickStatCard extends StatelessWidget {
  const _QuickStatCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
    this.onTap,
  });

  final IconData icon;
  final String label;
  final String value;
  final Color color;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        width: 280,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color.withValues(alpha: 0.3)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color, size: 32),
            const SizedBox(height: 12),
            Text(
              value,
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w700,
                color: color,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: theme.textTheme.bodyMedium,
            ),
          ],
        ),
      ),
    );
  }
}

class _ActionCard extends StatelessWidget {
  const _ActionCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
    this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: theme.colorScheme.onPrimaryContainer),
              ),
              const SizedBox(width: 20),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.chevron_right,
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
