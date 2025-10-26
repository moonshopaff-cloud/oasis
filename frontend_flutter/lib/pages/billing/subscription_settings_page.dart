import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:go_router/go_router.dart';

class SubscriptionSettingsPage extends ConsumerStatefulWidget {
  const SubscriptionSettingsPage({super.key});

  @override
  ConsumerState<SubscriptionSettingsPage> createState() =>
      _SubscriptionSettingsPageState();
}

class _SubscriptionSettingsPageState
    extends ConsumerState<SubscriptionSettingsPage> {
  bool _isLoading = true;
  String _currentPlan = 'free';
  String _status = 'active';
  Map<String, dynamic> _usage = {};
  Map<String, dynamic> _limits = {};
  bool _billingEnabled = false;

  @override
  void initState() {
    super.initState();
    _loadSubscriptionData();
  }

  Future<void> _loadSubscriptionData() async {
    try {
      final supabase = Supabase.instance.client;

      // Get current user's tenant
      final user = supabase.auth.currentUser;
      if (user == null) return;

      // Get tenant plan
      final tenantPlan = await supabase
          .from('tenant_plans')
          .select('plan, status')
          .single();

      // Get plan features/limits
      final features = await supabase
          .from('plan_features')
          .select()
          .eq('plan', tenantPlan['plan']);

      // Build limits map
      final limitsMap = <String, dynamic>{};
      for (final feature in features) {
        limitsMap[feature['feature_key']] = feature['limit_value'];
      }

      // Get current usage (mock for now - would come from analytics)
      final usageMap = {
        'invoices_per_month': 45,
        'clients_total': 28,
        'users_total': 1,
        'ai_requests_per_month': 5,
      };

      // Check if billing is enabled
      try {
        final response = await supabase.functions.invoke(
          'billing_checkout',
          body: {'check': true},
        );
        setState(() {
          _billingEnabled = response.status != 501;
        });
      } catch (e) {
        setState(() {
          _billingEnabled = false;
        });
      }

      setState(() {
        _currentPlan = tenantPlan['plan'];
        _status = tenantPlan['status'];
        _limits = limitsMap;
        _usage = usageMap;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
    }
  }

  String _getPlanDisplayName(String plan) {
    switch (plan) {
      case 'pro':
        return 'Pro';
      case 'enterprise':
        return 'Enterprise';
      default:
        return 'Free';
    }
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'active':
        return Colors.green;
      case 'trialing':
        return Colors.blue;
      case 'past_due':
        return Colors.orange;
      case 'canceled':
        return Colors.red;
      default:
        return Colors.grey;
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
        title: const Text('Abonnement'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildCurrentPlanCard(),
            const SizedBox(height: 24),
            _buildUsageSection(),
            const SizedBox(height: 24),
            _buildInvoiceHistorySection(),
            const SizedBox(height: 24),
            if (_currentPlan == 'free') _buildUpgradeSection(),
          ],
        ),
      ),
    );
  }

  Widget _buildCurrentPlanCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Plan actuel',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Text(
                          _getPlanDisplayName(_currentPlan),
                          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: Theme.of(context).primaryColor,
                              ),
                        ),
                        const SizedBox(width: 12),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: _getStatusColor(_status).withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            _status.toUpperCase(),
                            style: TextStyle(
                              color: _getStatusColor(_status),
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                if (_currentPlan != 'free' && _billingEnabled)
                  TextButton(
                    onPressed: () {
                      // Open billing portal or cancel flow
                    },
                    child: const Text('Gérer'),
                  ),
              ],
            ),
            if (!_billingEnabled) ...[
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.blue[50],
                  border: Border.all(color: Colors.blue[300]!),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    Icon(Icons.info_outline, color: Colors.blue[700], size: 20),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Facturation désactivée - Accès gratuit à toutes les fonctionnalités',
                        style: TextStyle(color: Colors.blue[900], fontSize: 13),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildUsageSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Utilisation',
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: 16),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              children: [
                _buildUsageBar(
                  label: 'Factures ce mois',
                  current: _usage['invoices_per_month'] ?? 0,
                  limit: _limits['invoices_per_month'],
                  icon: Icons.receipt_long,
                ),
                const SizedBox(height: 24),
                _buildUsageBar(
                  label: 'Clients totaux',
                  current: _usage['clients_total'] ?? 0,
                  limit: _limits['clients_total'],
                  icon: Icons.people,
                ),
                const SizedBox(height: 24),
                _buildUsageBar(
                  label: 'Utilisateurs',
                  current: _usage['users_total'] ?? 0,
                  limit: _limits['users_total'],
                  icon: Icons.person,
                ),
                const SizedBox(height: 24),
                _buildUsageBar(
                  label: 'Requêtes IA ce mois',
                  current: _usage['ai_requests_per_month'] ?? 0,
                  limit: _limits['ai_requests_per_month'],
                  icon: Icons.auto_awesome,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildUsageBar({
    required String label,
    required int current,
    required int? limit,
    required IconData icon,
  }) {
    final isUnlimited = limit == null;
    final percentage = isUnlimited ? 0.0 : (current / limit).clamp(0.0, 1.0);
    final isNearLimit = !isUnlimited && percentage > 0.8;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 20, color: Colors.grey[700]),
            const SizedBox(width: 8),
            Text(
              label,
              style: const TextStyle(fontWeight: FontWeight.w500),
            ),
            const Spacer(),
            Text(
              isUnlimited
                  ? '$current / Illimité'
                  : '$current / $limit',
              style: TextStyle(
                color: isNearLimit ? Colors.orange[700] : Colors.grey[600],
                fontWeight: isNearLimit ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: isUnlimited ? 0.05 : percentage,
            minHeight: 8,
            backgroundColor: Colors.grey[200],
            valueColor: AlwaysStoppedAnimation<Color>(
              isNearLimit
                  ? Colors.orange
                  : isUnlimited
                      ? Colors.green
                      : Theme.of(context).primaryColor,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildInvoiceHistorySection() {
    // Mock invoice history - would come from Stripe in production
    final invoices = _billingEnabled
        ? [
            {'date': '2025-10-01', 'amount': '29€', 'status': 'Payée'},
            {'date': '2025-09-01', 'amount': '29€', 'status': 'Payée'},
            {'date': '2025-08-01', 'amount': '29€', 'status': 'Payée'},
          ]
        : <Map<String, String>>[];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Historique des factures',
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: 16),
        Card(
          child: invoices.isEmpty
              ? Padding(
                  padding: const EdgeInsets.all(48.0),
                  child: Center(
                    child: Column(
                      children: [
                        Icon(
                          Icons.receipt_long_outlined,
                          size: 48,
                          color: Colors.grey[400],
                        ),
                        const SizedBox(height: 16),
                        Text(
                          _billingEnabled
                              ? 'Aucune facture disponible'
                              : 'Facturation désactivée - Aucune facture',
                          style: TextStyle(color: Colors.grey[600]),
                        ),
                      ],
                    ),
                  ),
                )
              : ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: invoices.length,
                  separatorBuilder: (context, index) => const Divider(),
                  itemBuilder: (context, index) {
                    final invoice = invoices[index];
                    return ListTile(
                      leading: const Icon(Icons.receipt),
                      title: Text('Facture ${invoice['date']}'),
                      subtitle: Text(invoice['status']!),
                      trailing: Text(
                        invoice['amount']!,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      onTap: () {
                        // Download invoice PDF
                      },
                    );
                  },
                ),
        ),
      ],
    );
  }

  Widget _buildUpgradeSection() {
    return Card(
      color: Theme.of(context).primaryColor.withValues(alpha: 0.1),
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Row(
          children: [
            Icon(
              Icons.rocket_launch,
              size: 48,
              color: Theme.of(context).primaryColor,
            ),
            const SizedBox(width: 24),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Passez au plan Pro',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Débloquez toutes les fonctionnalités et augmentez vos limites',
                    style: TextStyle(color: Colors.grey[700]),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 24),
            ElevatedButton(
              onPressed: _billingEnabled
                  ? () => context.push('/pricing')
                  : null,
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(
                  horizontal: 32,
                  vertical: 16,
                ),
              ),
              child: Text(
                _billingEnabled ? 'Voir les plans' : 'Billing off',
              ),
            ),
          ],
        ),
      ),
    );
  }
}
