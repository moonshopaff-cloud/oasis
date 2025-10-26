import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class SubscriptionChangePage extends ConsumerStatefulWidget {
  const SubscriptionChangePage({super.key});

  @override
  ConsumerState<SubscriptionChangePage> createState() =>
      _SubscriptionChangePageState();
}

class _SubscriptionChangePageState
    extends ConsumerState<SubscriptionChangePage> {
  String _selectedPlan = 'growth';

  final plans = [
    {
      'id': 'starter',
      'name': 'Starter',
      'price': 49.00,
      'modules': 3,
      'users': 2,
      'storage': '1 GB',
      'features': [
        'Modules de base inclus',
        'Support email',
        '1 GB de stockage',
        '100 clients max',
      ],
    },
    {
      'id': 'growth',
      'name': 'Growth',
      'price': 149.00,
      'modules': 10,
      'users': 10,
      'storage': '10 GB',
      'features': [
        'Tous les modules disponibles',
        'Support prioritaire',
        '10 GB de stockage',
        'Clients illimités',
        'Analytics avancés',
      ],
      'recommended': true,
    },
    {
      'id': 'enterprise',
      'name': 'Enterprise',
      'price': 499.00,
      'modules': -1, // illimité
      'users': -1, // illimité
      'storage': '100 GB',
      'features': [
        'Modules illimités',
        'Support dédié 24/7',
        '100 GB de stockage',
        'SLA garanti',
        'Formations incluses',
        'API personnalisée',
      ],
    },
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Modifier mon plan'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Choisissez votre nouveau plan',
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Changez de plan à tout moment. Les modifications prennent effet immédiatement.',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 32),

            // Plans grid
            LayoutBuilder(
              builder: (context, constraints) {
                final crossAxisCount = constraints.maxWidth > 900 ? 3 : 1;
                return Wrap(
                  spacing: 16,
                  runSpacing: 16,
                  children: plans.map((plan) {
                    final isSelected = _selectedPlan == plan['id'];
                    final isRecommended = plan['recommended'] == true;
                    return SizedBox(
                      width: crossAxisCount == 1
                          ? double.infinity
                          : (constraints.maxWidth - 32) / 3,
                      child: _PlanCard(
                        name: plan['name'] as String,
                        price: plan['price'] as double,
                        features: plan['features'] as List<String>,
                        isSelected: isSelected,
                        isRecommended: isRecommended,
                        onSelect: () {
                          setState(() {
                            _selectedPlan = plan['id'] as String;
                          });
                        },
                      ),
                    );
                  }).toList(),
                );
              },
            ),

            const SizedBox(height: 32),

            // Confirm button
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: () {
                  _showConfirmDialog(context);
                },
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.all(20),
                ),
                child: const Text('Confirmer le changement'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showConfirmDialog(BuildContext context) {
    final selectedPlan = plans.firstWhere(
      (plan) => plan['id'] == _selectedPlan,
    );

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirmer le changement de plan'),
        content: Text(
          'Vous allez passer au plan ${selectedPlan['name']} à ${selectedPlan['price']}€/mois.\n\nLe changement sera effectif immédiatement et le prochain paiement sera ajusté au prorata.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Annuler'),
          ),
          FilledButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    'Plan modifié avec succès vers ${selectedPlan['name']}',
                  ),
                ),
              );
            },
            child: const Text('Confirmer'),
          ),
        ],
      ),
    );
  }
}

class _PlanCard extends StatelessWidget {
  const _PlanCard({
    required this.name,
    required this.price,
    required this.features,
    required this.isSelected,
    required this.isRecommended,
    required this.onSelect,
  });

  final String name;
  final double price;
  final List<String> features;
  final bool isSelected;
  final bool isRecommended;
  final VoidCallback onSelect;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Card(
      elevation: isSelected ? 4 : 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: isSelected ? colorScheme.primary : Colors.transparent,
          width: 2,
        ),
      ),
      child: InkWell(
        onTap: onSelect,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (isRecommended)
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
                    'RECOMMANDÉ',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: colorScheme.onPrimary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              if (isRecommended) const SizedBox(height: 16),
              Text(
                name,
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${price.toStringAsFixed(0)}€',
                    style: theme.textTheme.displaySmall?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: colorScheme.primary,
                    ),
                  ),
                  const SizedBox(width: 4),
                  Padding(
                    padding: const EdgeInsets.only(top: 12),
                    child: Text(
                      '/mois',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              const Divider(),
              const SizedBox(height: 16),
              ...features.map((feature) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Row(
                    children: [
                      Icon(
                        Icons.check_circle,
                        color: colorScheme.primary,
                        size: 20,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          feature,
                          style: theme.textTheme.bodyMedium,
                        ),
                      ),
                    ],
                  ),
                );
              }),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: isSelected
                    ? FilledButton.icon(
                        onPressed: onSelect,
                        icon: const Icon(Icons.check),
                        label: const Text('Plan sélectionné'),
                      )
                    : OutlinedButton(
                        onPressed: onSelect,
                        child: const Text('Choisir ce plan'),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
