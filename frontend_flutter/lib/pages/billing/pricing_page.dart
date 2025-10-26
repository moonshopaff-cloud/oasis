import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class PricingPage extends ConsumerStatefulWidget {
  const PricingPage({super.key});

  @override
  ConsumerState<PricingPage> createState() => _PricingPageState();
}

class _PricingPageState extends ConsumerState<PricingPage> {
  bool _billingEnabled = false;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _checkBillingStatus();
  }

  Future<void> _checkBillingStatus() async {
    // Check if billing is enabled via Edge Function
    try {
      final response = await Supabase.instance.client.functions.invoke(
        'billing_checkout',
        body: {'check': true},
      );
      setState(() {
        _billingEnabled = response.status != 501;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _billingEnabled = false;
        _isLoading = false;
      });
    }
  }

  Future<void> _subscribe(String plan) async {
    if (!_billingEnabled) {
      _showBillingDisabledDialog();
      return;
    }

    // Call billing_checkout Edge Function
    try {
      final response = await Supabase.instance.client.functions.invoke(
        'billing_checkout',
        body: {
          'priceId': plan == 'pro' ? 'price_pro' : 'price_enterprise',
          'successUrl': '${Uri.base.origin}/billing/success',
          'cancelUrl': '${Uri.base.origin}/pricing',
        },
      );

      if (response.data != null && response.data['url'] != null) {
        // Redirect to Stripe checkout
        // In web: window.location.href = response.data['url'];
      }
    } catch (e) {
      _showError('Erreur lors de la souscription: $e');
    }
  }

  void _showBillingDisabledDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Facturation désactivée'),
        content: const Text(
          'La facturation n\'est pas activée sur cette instance. '
          'Contactez l\'administrateur pour activer Stripe et les abonnements payants.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  void _showError(String message) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Tarifs'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          children: [
            Text(
              'Choisissez le plan qui vous convient',
              style: Theme.of(context).textTheme.headlineMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              'Profitez de 14 jours d\'essai gratuit sur les plans payants',
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: Colors.grey[600],
                  ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 48),
            if (!_billingEnabled)
              Container(
                padding: const EdgeInsets.all(16),
                margin: const EdgeInsets.only(bottom: 24),
                decoration: BoxDecoration(
                  color: Colors.orange[50],
                  border: Border.all(color: Colors.orange[300]!),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    Icon(Icons.info_outline, color: Colors.orange[700]),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Facturation désactivée - Tous les plans sont actuellement gratuits',
                        style: TextStyle(color: Colors.orange[900]),
                      ),
                    ),
                  ],
                ),
              ),
            LayoutBuilder(
              builder: (context, constraints) {
                if (constraints.maxWidth > 900) {
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(child: _buildFreePlanCard()),
                      const SizedBox(width: 16),
                      Expanded(child: _buildProPlanCard()),
                      const SizedBox(width: 16),
                      Expanded(child: _buildEnterprisePlanCard()),
                    ],
                  );
                } else {
                  return Column(
                    children: [
                      _buildFreePlanCard(),
                      const SizedBox(height: 16),
                      _buildProPlanCard(),
                      const SizedBox(height: 16),
                      _buildEnterprisePlanCard(),
                    ],
                  );
                }
              },
            ),
            const SizedBox(height: 48),
            _buildComparisonTable(),
          ],
        ),
      ),
    );
  }

  Widget _buildFreePlanCard() {
    return _buildPlanCard(
      name: 'Free',
      price: '0€',
      period: 'par mois',
      description: 'Parfait pour démarrer',
      features: [
        '100 factures/mois',
        '50 clients max',
        '2 utilisateurs',
        '10 requêtes IA/mois',
        'Support par email',
      ],
      buttonLabel: 'Plan actuel',
      onPressed: null,
      isPopular: false,
    );
  }

  Widget _buildProPlanCard() {
    return _buildPlanCard(
      name: 'Pro',
      price: '29€',
      period: 'par mois',
      description: 'Pour les entreprises en croissance',
      features: [
        'Factures illimitées',
        'Clients illimités',
        '10 utilisateurs',
        '1000 requêtes IA/mois',
        'Branding personnalisé',
        'Accès API',
        'Support prioritaire',
      ],
      buttonLabel: _billingEnabled ? 'S\'abonner' : 'Gratuit (billing off)',
      onPressed: _billingEnabled ? () => _subscribe('pro') : null,
      isPopular: true,
    );
  }

  Widget _buildEnterprisePlanCard() {
    return _buildPlanCard(
      name: 'Enterprise',
      price: '99€',
      period: 'par mois',
      description: 'Pour les grandes organisations',
      features: [
        'Tout illimité',
        'Utilisateurs illimités',
        'Requêtes IA illimitées',
        'White label',
        'SLA garantie',
        'Support dédié 24/7',
        'Formation personnalisée',
        'Infrastructure dédiée',
      ],
      buttonLabel: _billingEnabled ? 'Contacter' : 'Gratuit (billing off)',
      onPressed: _billingEnabled ? () => _subscribe('enterprise') : null,
      isPopular: false,
    );
  }

  Widget _buildPlanCard({
    required String name,
    required String price,
    required String period,
    required String description,
    required List<String> features,
    required String buttonLabel,
    required VoidCallback? onPressed,
    required bool isPopular,
  }) {
    return Card(
      elevation: isPopular ? 8 : 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: isPopular
            ? BorderSide(color: Theme.of(context).primaryColor, width: 2)
            : BorderSide.none,
      ),
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (isPopular)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                decoration: BoxDecoration(
                  color: Theme.of(context).primaryColor,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Text(
                  'POPULAIRE',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            if (isPopular) const SizedBox(height: 16),
            Text(
              name,
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 8),
            Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Text(
                  price,
                  style: Theme.of(context).textTheme.displaySmall?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: Theme.of(context).primaryColor,
                      ),
                ),
                const SizedBox(width: 4),
                Text(
                  period,
                  style: TextStyle(color: Colors.grey[600]),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              description,
              style: TextStyle(color: Colors.grey[600]),
            ),
            const SizedBox(height: 24),
            ...features.map(
              (feature) => Padding(
                padding: const EdgeInsets.only(bottom: 12.0),
                child: Row(
                  children: [
                    Icon(
                      Icons.check_circle,
                      size: 20,
                      color: Colors.green[600],
                    ),
                    const SizedBox(width: 12),
                    Expanded(child: Text(feature)),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: onPressed,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  backgroundColor: isPopular ? Theme.of(context).primaryColor : null,
                  foregroundColor: isPopular ? Colors.white : null,
                ),
                child: Text(buttonLabel),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildComparisonTable() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Comparaison détaillée',
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        const SizedBox(height: 24),
        Card(
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: DataTable(
              columns: const [
                DataColumn(label: Text('Fonctionnalité')),
                DataColumn(label: Text('Free')),
                DataColumn(label: Text('Pro')),
                DataColumn(label: Text('Enterprise')),
              ],
              rows: [
                _buildComparisonRow('Factures/mois', '100', 'Illimité', 'Illimité'),
                _buildComparisonRow('Clients', '50', 'Illimité', 'Illimité'),
                _buildComparisonRow('Utilisateurs', '2', '10', 'Illimité'),
                _buildComparisonRow('IA/mois', '10', '1000', 'Illimité'),
                _buildComparisonRow('Branding', '✗', '✓', '✓'),
                _buildComparisonRow('API', '✗', '✓', '✓'),
                _buildComparisonRow('White label', '✗', '✗', '✓'),
                _buildComparisonRow('SLA', '✗', '✗', '✓'),
                _buildComparisonRow('Support', 'Email', 'Prioritaire', 'Dédié 24/7'),
              ],
            ),
          ),
        ),
      ],
    );
  }

  DataRow _buildComparisonRow(String feature, String free, String pro, String enterprise) {
    return DataRow(
      cells: [
        DataCell(Text(feature, style: const TextStyle(fontWeight: FontWeight.w500))),
        DataCell(Text(free)),
        DataCell(Text(pro)),
        DataCell(Text(enterprise)),
      ],
    );
  }
}
