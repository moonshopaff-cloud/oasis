import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:oasis/router/app_routes.dart';

class SubscriptionDetailsPage extends ConsumerWidget {
  const SubscriptionDetailsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final dateFormatter = DateFormat('dd MMMM yyyy', 'fr_FR');

    // Mock subscription data
    final subscription = {
      'plan': 'Growth',
      'status': 'active',
      'price': 149.00,
      'billingCycle': 'monthly',
      'nextBillingDate': DateTime.now().add(const Duration(days: 15)),
      'startDate': DateTime.now().subtract(const Duration(days: 180)),
      'modules': [
        'POS Pro',
        'Stock avancé',
        'Comptabilité Pro',
        'AI Copilot',
        'Réservations',
        'Menu digital QR',
        'Support & tickets',
        'Reporting & BI',
        'RGPD complet',
      ],
    };

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mon abonnement'),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () {
              context.go(AppRoutePath.billingSubscriptionChange);
            },
            tooltip: 'Modifier l\'abonnement',
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Current plan card
            Card(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: colorScheme.primaryContainer,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Icon(
                            Icons.workspace_premium,
                            color: colorScheme.onPrimaryContainer,
                            size: 32,
                          ),
                        ),
                        const SizedBox(width: 20),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Plan ${subscription['plan']}',
                                style: theme.textTheme.headlineSmall?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: colorScheme.primary,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  'ACTIF',
                                  style: theme.textTheme.labelMedium?.copyWith(
                                    color: colorScheme.onPrimary,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              '${subscription['price']} €',
                              style: theme.textTheme.headlineMedium?.copyWith(
                                fontWeight: FontWeight.w700,
                                color: colorScheme.primary,
                              ),
                            ),
                            Text(
                              '/ mois',
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    const Divider(),
                    const SizedBox(height: 20),
                    Row(
                      children: [
                        Expanded(
                          child: _InfoTile(
                            icon: Icons.calendar_today,
                            label: 'Prochain paiement',
                            value: dateFormatter.format(
                              subscription['nextBillingDate'] as DateTime,
                            ),
                          ),
                        ),
                        Expanded(
                          child: _InfoTile(
                            icon: Icons.event_available,
                            label: 'Membre depuis',
                            value: dateFormatter.format(
                              subscription['startDate'] as DateTime,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 24),

            // Active modules
            Text(
              'Modules actifs (${(subscription['modules'] as List).length})',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children:
                      (subscription['modules'] as List<String>).map((module) {
                    return Chip(
                      label: Text(module),
                      avatar: const Icon(Icons.check_circle, size: 18),
                    );
                  }).toList(),
                ),
              ),
            ),

            const SizedBox(height: 24),

            // Action buttons
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: () {
                  context.go(AppRoutePath.billingSubscriptionChange);
                },
                icon: const Icon(Icons.upgrade),
                label: const Text('Modifier mon plan'),
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.all(20),
                ),
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () {
                  context.go(AppRoutePath.marketplace);
                },
                icon: const Icon(Icons.add_circle_outline),
                label: const Text('Ajouter des modules'),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.all(20),
                ),
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () {
                  context.go(AppRoutePath.billingSubscriptionCancel);
                },
                icon: const Icon(Icons.cancel_outlined),
                label: const Text('Annuler l\'abonnement'),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.all(20),
                  foregroundColor: colorScheme.error,
                ),
              ),
            ),

            const SizedBox(height: 32),

            // Info box
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: colorScheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Icon(Icons.info_outline, color: colorScheme.primary),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Votre abonnement se renouvelle automatiquement chaque mois. Vous pouvez le modifier ou l\'annuler à tout moment.',
                      style: theme.textTheme.bodySmall,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoTile extends StatelessWidget {
  const _InfoTile({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Row(
      children: [
        Icon(icon, size: 20, color: theme.colorScheme.primary),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                value,
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
