import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import '../services/pricing_service_2026.dart';

/// Provider pour le service de pricing
final pricingServiceProvider =
    ChangeNotifierProvider<PricingService2026>((ref) {
  return PricingService2026();
});

/// Widget principal pour la sélection de plan Oasis 2026
/// Interface moderne avec pricing TTC transparent
class PricingSelector2026 extends ConsumerStatefulWidget {
  final String? currentPlanCode;
  final Function(String planCode)? onPlanSelected;
  final bool showComparison;
  final bool allowUpgradeOnly;

  const PricingSelector2026({
    super.key,
    this.currentPlanCode,
    this.onPlanSelected,
    this.showComparison = false,
    this.allowUpgradeOnly = false,
  });

  @override
  ConsumerState<PricingSelector2026> createState() =>
      _PricingSelector2026State();
}

class _PricingSelector2026State extends ConsumerState<PricingSelector2026> {
  String selectedBillingCycle = 'monthly';
  String? selectedPlanCode;

  @override
  void initState() {
    super.initState();
    selectedPlanCode = widget.currentPlanCode;
    // Charger les données au démarrage
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(pricingServiceProvider).loadPricingData();
    });
  }

  @override
  Widget build(BuildContext context) {
    final pricingService = ref.watch(pricingServiceProvider);

    if (pricingService.isLoading) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    if (pricingService.error != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, size: 48, color: Colors.red[400]),
            const SizedBox(height: 16),
            Text(
              'Erreur: ${pricingService.error}',
              style: TextStyle(color: Colors.red[700]),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () => pricingService.loadPricingData(),
              child: const Text('Réessayer'),
            ),
          ],
        ),
      );
    }

    final plans = pricingService.plans;
    if (plans.isEmpty) {
      return const Center(
        child: Text('Aucun plan disponible'),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildHeader(),
        const SizedBox(height: 24),
        _buildBillingToggle(),
        const SizedBox(height: 32),
        _buildPlansGrid(plans),
        if (widget.showComparison) ...[
          const SizedBox(height: 32),
          _buildComparisonTable(plans),
        ],
        const SizedBox(height: 24),
        _buildFooter(),
      ],
    );
  }

  Widget _buildHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Choisissez votre plan Oasis 2026',
          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
        const SizedBox(height: 8),
        Text(
          'Tous les prix sont TTC (TVA 20% incluse). Upgrade ou downgrade à tout moment.',
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                color: Colors.grey[600],
              ),
        ),
      ],
    );
  }

  Widget _buildBillingToggle() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.grey[100],
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildBillingOption('monthly', 'Mensuel'),
          _buildBillingOption('yearly', 'Annuel'),
        ],
      ),
    );
  }

  Widget _buildBillingOption(String value, String label) {
    final isSelected = selectedBillingCycle == value;
    return GestureDetector(
      onTap: () {
        setState(() {
          selectedBillingCycle = value;
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color:
              isSelected ? Theme.of(context).primaryColor : Colors.transparent,
          borderRadius: BorderRadius.circular(6),
        ),
        child: Row(
          children: [
            Text(
              label,
              style: TextStyle(
                color: isSelected ? Colors.white : Colors.grey[700],
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
              ),
            ),
            if (value == 'yearly') ...[
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: isSelected
                      ? Colors.white.withValues(alpha: 0.2)
                      : Colors.green[100],
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  '-8%',
                  style: TextStyle(
                    fontSize: 12,
                    color: isSelected ? Colors.white : Colors.green[700],
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildPlansGrid(List<PricingPlan2026> plans) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth > 1200;
        final itemsPerRow = isWide ? 3 : (constraints.maxWidth > 800 ? 2 : 1);

        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: itemsPerRow,
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
            childAspectRatio: 0.75,
          ),
          itemCount: plans.length,
          itemBuilder: (context, index) {
            final plan = plans[index];
            final isPopular = plan.planCode == 'business';
            final isSelected = plan.planCode == selectedPlanCode;
            final isCurrent = plan.planCode == widget.currentPlanCode;

            return _buildPlanCard(plan, isPopular, isSelected, isCurrent);
          },
        );
      },
    );
  }

  Widget _buildPlanCard(
      PricingPlan2026 plan, bool isPopular, bool isSelected, bool isCurrent) {
    final price =
        selectedBillingCycle == 'yearly' ? plan.priceYearly : plan.priceMonthly;
    final savings = selectedBillingCycle == 'yearly' ? plan.yearlySavings : 0;

    return Card(
      elevation: isSelected ? 8 : (isPopular ? 4 : 2),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: isSelected
              ? Theme.of(context).primaryColor
              : (isPopular ? Colors.orange : Colors.transparent),
          width: isSelected ? 2 : (isPopular ? 2 : 0),
        ),
      ),
      child: Stack(
        children: [
          // Badge populaire
          if (isPopular)
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 8),
                decoration: BoxDecoration(
                  color: Colors.orange,
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(12),
                    topRight: Radius.circular(12),
                  ),
                ),
                child: const Text(
                  'POPULAIRE',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
              ),
            ),

          // Badge actuel
          if (isCurrent)
            Positioned(
              top: 8,
              right: 8,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.blue,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Text(
                  'ACTUEL',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),

          Padding(
            padding: EdgeInsets.all(20).copyWith(
              top: isPopular ? 40 : 20,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Nom du plan
                Text(
                  plan.planName,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),

                // Description
                Text(
                  plan.planDescription,
                  style: TextStyle(
                    color: Colors.grey[600],
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 16),

                // Prix
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      '${price.toStringAsFixed(0)}€',
                      style: const TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      selectedBillingCycle == 'yearly' ? '/an' : '/mois',
                      style: TextStyle(
                        color: Colors.grey[600],
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),

                // Économies annuelles
                if (selectedBillingCycle == 'yearly' && savings > 0) ...[
                  const SizedBox(height: 4),
                  Text(
                    'Économie: ${savings.toStringAsFixed(0)}€/an',
                    style: TextStyle(
                      color: Colors.green[600],
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],

                const SizedBox(height: 16),

                // Caractéristiques principales
                ...plan.features.take(5).map((feature) => Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Row(
                        children: [
                          Icon(Icons.check, color: Colors.green[600], size: 16),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              feature,
                              style: const TextStyle(fontSize: 13),
                            ),
                          ),
                        ],
                      ),
                    )),

                const Spacer(),

                // Bouton de sélection
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: isCurrent
                        ? null
                        : () {
                            setState(() {
                              selectedPlanCode = plan.planCode;
                            });
                            widget.onPlanSelected?.call(plan.planCode);
                          },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: isSelected
                          ? Theme.of(context).primaryColor
                          : (isCurrent ? Colors.grey : null),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: Text(
                      isCurrent
                          ? 'Plan actuel'
                          : (isSelected ? 'Sélectionné' : 'Choisir ce plan'),
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildComparisonTable(List<PricingPlan2026> plans) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Comparaison détaillée',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 16),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: DataTable(
                columns: [
                  const DataColumn(label: Text('Caractéristique')),
                  ...plans.map((plan) => DataColumn(
                        label: Text(plan.planName,
                            style:
                                const TextStyle(fontWeight: FontWeight.bold)),
                      )),
                ],
                rows: [
                  _buildComparisonRow('Prix mensuel TTC',
                      plans.map((p) => p.formattedPriceMonthly).toList()),
                  _buildComparisonRow('Prix annuel TTC',
                      plans.map((p) => p.formattedPriceYearly).toList()),
                  _buildComparisonRow(
                      'Utilisateurs max',
                      plans
                          .map((p) => p.hasUserLimit
                              ? p.maxUsers.toString()
                              : 'Illimité')
                          .toList()),
                  _buildComparisonRow(
                      'Clients max',
                      plans
                          .map((p) => p.hasClientLimit
                              ? p.maxClients.toString()
                              : 'Illimité')
                          .toList()),
                  _buildComparisonRow('Stockage',
                      plans.map((p) => '${p.maxStorageGb} GB').toList()),
                  _buildComparisonRow(
                      'Tokens IA/mois',
                      plans
                          .map((p) => p.hasTokenLimit
                              ? p.aiTokensMonthly.toString()
                              : 'Illimité')
                          .toList()),
                  _buildComparisonRow('Support',
                      plans.map((p) => p.formattedSupportLevel).toList()),
                  _buildComparisonRow(
                      'Modules inclus',
                      plans
                          .map((p) => p.includedModules.length.toString())
                          .toList()),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  DataRow _buildComparisonRow(String feature, List<String> values) {
    return DataRow(
      cells: [
        DataCell(
            Text(feature, style: const TextStyle(fontWeight: FontWeight.w500))),
        ...values.map((value) => DataCell(Text(value))),
      ],
    );
  }

  Widget _buildFooter() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Icon(Icons.security, color: Colors.green[600], size: 20),
              const SizedBox(width: 8),
              const Expanded(
                  child: Text('Paiement sécurisé SSL - Satisfaction garantie')),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Icon(Icons.update, color: Colors.blue[600], size: 20),
              const SizedBox(width: 8),
              const Expanded(
                  child: Text('Changement de plan à tout moment - Sans frais')),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Icon(Icons.support_agent, color: Colors.orange[600], size: 20),
              const SizedBox(width: 8),
              const Expanded(
                  child:
                      Text('Support francophone inclus dans tous les plans')),
            ],
          ),
        ],
      ),
    );
  }
}

/// Widget pour afficher les add-ons disponibles
class AddonsSelector2026 extends ConsumerStatefulWidget {
  final String planCode;
  final List<String> selectedAddonCodes;
  final Function(List<String> addonCodes)? onAddonsChanged;

  const AddonsSelector2026({
    super.key,
    required this.planCode,
    this.selectedAddonCodes = const [],
    this.onAddonsChanged,
  });

  @override
  ConsumerState<AddonsSelector2026> createState() => _AddonsSelector2026State();
}

class _AddonsSelector2026State extends ConsumerState<AddonsSelector2026> {
  List<String> selectedAddons = [];

  @override
  void initState() {
    super.initState();
    selectedAddons = List.from(widget.selectedAddonCodes);
  }

  @override
  Widget build(BuildContext context) {
    final pricingService = ref.watch(pricingServiceProvider);
    final addons = pricingService.addons;

    if (addons.isEmpty) return const SizedBox.shrink();

    final categories = addons.map((a) => a.category).toSet().toList();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Add-ons disponibles',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 16),
            ...categories.map((category) => _buildAddonCategory(
                  category,
                  addons.where((a) => a.category == category).toList(),
                )),
          ],
        ),
      ),
    );
  }

  Widget _buildAddonCategory(String category, List<PricingAddon2026> addons) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          addons.first.formattedCategory,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        ...addons.map((addon) => CheckboxListTile(
              title: Text(addon.addonName),
              subtitle: Text(addon.addonDescription),
              secondary: Text(
                addon.formattedPrice,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
              value: selectedAddons.contains(addon.addonCode),
              onChanged: (bool? value) {
                setState(() {
                  if (value == true) {
                    selectedAddons.add(addon.addonCode);
                  } else {
                    selectedAddons.remove(addon.addonCode);
                  }
                });
                widget.onAddonsChanged?.call(selectedAddons);
              },
            )),
        const SizedBox(height: 16),
      ],
    );
  }
}
