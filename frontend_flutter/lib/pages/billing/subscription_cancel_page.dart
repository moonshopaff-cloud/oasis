import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

class SubscriptionCancelPage extends ConsumerStatefulWidget {
  const SubscriptionCancelPage({super.key});

  @override
  ConsumerState<SubscriptionCancelPage> createState() =>
      _SubscriptionCancelPageState();
}

class _SubscriptionCancelPageState
    extends ConsumerState<SubscriptionCancelPage> {
  String? _selectedReason;
  final _feedbackController = TextEditingController();

  final reasons = [
    {'id': 'expensive', 'label': 'Trop cher'},
    {'id': 'features', 'label': 'Fonctionnalités manquantes'},
    {'id': 'switching', 'label': 'Je passe à un concurrent'},
    {'id': 'temporary', 'label': 'Pause temporaire'},
    {'id': 'other', 'label': 'Autre raison'},
  ];

  @override
  void dispose() {
    _feedbackController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final dateFormatter = DateFormat('dd MMMM yyyy', 'fr_FR');
    final endDate = DateTime.now().add(const Duration(days: 15));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Annuler l\'abonnement'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: colorScheme.errorContainer.withValues(alpha: 0.3),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Icon(Icons.warning_amber, color: colorScheme.error, size: 32),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Vous êtes sur le point d\'annuler',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: colorScheme.error,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Votre abonnement restera actif jusqu\'au ${dateFormatter.format(endDate)}',
                          style: theme.textTheme.bodyMedium,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 32),

            Text(
              'Pourquoi nous quittez-vous ?',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Votre retour nous aidera à améliorer Oasis',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 20),

            // Reasons
            ...reasons.map((reason) {
              final isSelected = _selectedReason == reason['id'];
              return RadioListTile<String>(
                value: reason['id']!,
                groupValue: _selectedReason,
                onChanged: (value) {
                  setState(() {
                    _selectedReason = value;
                  });
                },
                title: Text(reason['label']!),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                tileColor: isSelected
                    ? colorScheme.primaryContainer.withValues(alpha: 0.3)
                    : null,
              );
            }),

            const SizedBox(height: 24),

            // Additional feedback
            Text(
              'Détails supplémentaires (optionnel)',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _feedbackController,
              maxLines: 4,
              decoration: const InputDecoration(
                hintText: 'Partagez-nous vos suggestions d\'amélioration...',
              ),
            ),

            const SizedBox(height: 32),

            // What you'll lose
            Card(
              color: colorScheme.surfaceContainerHighest,
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.cancel, color: colorScheme.error),
                        const SizedBox(width: 12),
                        Text(
                          'Ce que vous perdrez',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    ...[
                      'Accès à tous vos modules actifs',
                      'Historique complet de vos données',
                      'Support technique prioritaire',
                      'Intégrations et API',
                      'Rapports et analytics',
                    ].map((item) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Row(
                          children: [
                            Icon(
                              Icons.close,
                              color: colorScheme.error,
                              size: 20,
                            ),
                            const SizedBox(width: 12),
                            Expanded(child: Text(item)),
                          ],
                        ),
                      );
                    }),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 24),

            // Alternative offer
            Card(
              color: colorScheme.primaryContainer.withValues(alpha: 0.3),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.lightbulb, color: colorScheme.primary),
                        const SizedBox(width: 12),
                        Text(
                          'Offre spéciale',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Avant de partir, que diriez-vous d\'un mois à -50% pour essayer de nouvelles fonctionnalités ?',
                      style: theme.textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 16),
                    FilledButton.tonalIcon(
                      onPressed: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                                'Offre appliquée ! Réduction de 50% pour 1 mois'),
                          ),
                        );
                        Navigator.pop(context);
                      },
                      icon: const Icon(Icons.discount),
                      label: const Text('Profiter de l\'offre'),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 32),

            // Cancel button
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: _selectedReason == null
                    ? null
                    : () => _showFinalConfirmation(context),
                style: FilledButton.styleFrom(
                  backgroundColor: colorScheme.error,
                  foregroundColor: colorScheme.onError,
                  padding: const EdgeInsets.all(20),
                ),
                child: const Text('Confirmer l\'annulation'),
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: () => Navigator.pop(context),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.all(20),
                ),
                child: const Text('Conserver mon abonnement'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showFinalConfirmation(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Dernière confirmation'),
        content: const Text(
          'Êtes-vous absolument certain de vouloir annuler votre abonnement Oasis ?\n\nCette action est irréversible et vous perdrez l\'accès à tous vos modules et données.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Non, garder mon abonnement'),
          ),
          FilledButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text(
                    'Abonnement annulé. Vous recevrez un email de confirmation.',
                  ),
                ),
              );
            },
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
            child: const Text('Oui, annuler définitivement'),
          ),
        ],
      ),
    );
  }
}
