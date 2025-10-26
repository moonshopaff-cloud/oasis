import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Service de gestion du pricing Oasis 2026
/// Gère les plans TTC, add-ons, et calculs de prix
class PricingService2026 extends ChangeNotifier {
  final SupabaseClient _supabase = Supabase.instance.client;

  // Cache local des plans et add-ons
  List<PricingPlan2026> _plans = [];
  List<PricingAddon2026> _addons = [];
  bool _isLoading = false;
  String? _error;

  // Getters
  List<PricingPlan2026> get plans => _plans;
  List<PricingAddon2026> get addons => _addons;
  bool get isLoading => _isLoading;
  String? get error => _error;

  /// Charge tous les plans et add-ons depuis Supabase
  Future<void> loadPricingData() async {
    _setLoading(true);
    _setError(null);

    try {
      // Charger les plans
      await _loadPlans();

      // Charger les add-ons
      await _loadAddons();

      debugPrint(
          '✅ Pricing 2026 chargé: ${_plans.length} plans, ${_addons.length} add-ons');
    } catch (e) {
      _setError('Erreur chargement pricing: ${e.toString()}');
      debugPrint('❌ Erreur pricing: $e');
    } finally {
      _setLoading(false);
    }
  }

  /// Charge les plans depuis la base
  Future<void> _loadPlans() async {
    final response = await _supabase
        .from('pricing_plans')
        .select()
        .eq('is_active', true)
        .order('display_order');

    _plans = (response as List)
        .map((json) => PricingPlan2026.fromJson(json))
        .toList();
  }

  /// Charge les add-ons depuis la base
  Future<void> _loadAddons() async {
    final response = await _supabase
        .from('pricing_addons_2026')
        .select()
        .eq('is_active', true)
        .order('category, addon_name');

    _addons = (response as List)
        .map((json) => PricingAddon2026.fromJson(json))
        .toList();
  }

  /// Récupère un plan par son code
  PricingPlan2026? getPlanByCode(String planCode) {
    try {
      return _plans.firstWhere((plan) => plan.planCode == planCode);
    } catch (e) {
      return null;
    }
  }

  /// Récupère les add-ons par catégorie
  List<PricingAddon2026> getAddonsByCategory(String category) {
    return _addons.where((addon) => addon.category == category).toList();
  }

  /// Calcule le prix total avec plan de base + add-ons
  Future<PricingCalculation> calculateTotalPrice({
    required String planCode,
    List<String> addonCodes = const [],
    int usersCount = 1,
    String billingCycle = 'monthly',
  }) async {
    try {
      final response =
          await _supabase.rpc('calculate_total_price_2026', params: {
        'plan_code': planCode,
        'addon_codes': addonCodes,
        'users_count': usersCount,
        'billing_cycle': billingCycle,
      });

      return PricingCalculation.fromJson(response);
    } catch (e) {
      debugPrint('❌ Erreur calcul prix: $e');
      throw Exception('Erreur calcul prix: ${e.toString()}');
    }
  }

  /// Compare les plans pour affichage
  List<PlanComparison> getPlansComparison() {
    return _plans
        .map((plan) => PlanComparison(
              plan: plan,
              isPopular:
                  plan.planCode == 'business', // Plan Business = populaire
              savings: _calculateYearlySavings(plan),
              pricePerUser: _calculatePricePerUser(plan),
            ))
        .toList();
  }

  /// Calcule les économies annuelles
  double _calculateYearlySavings(PricingPlan2026 plan) {
    if (plan.priceMonthly == 0) return 0;
    final monthlyTotal = plan.priceMonthly * 12;
    return monthlyTotal - plan.priceYearly;
  }

  /// Calcule le prix par utilisateur
  double _calculatePricePerUser(PricingPlan2026 plan) {
    if (plan.maxUsers <= 0) return plan.priceMonthly; // Illimité
    return plan.priceMonthly / plan.maxUsers;
  }

  /// Migre un utilisateur vers un nouveau plan
  Future<bool> migrateToPlan({
    required String userId,
    required String oldPlanCode,
    required String newPlanCode,
    String migrationType = 'manual',
    String? notes,
  }) async {
    try {
      await _supabase.from('pricing_migrations_log').insert({
        'user_id': userId,
        'old_plan_code': oldPlanCode,
        'new_plan_code': newPlanCode,
        'migration_type': migrationType,
        'notes': notes,
        'migration_version': '2026.1.0',
      });

      debugPrint('✅ Migration $oldPlanCode → $newPlanCode pour $userId');
      return true;
    } catch (e) {
      debugPrint('❌ Erreur migration: $e');
      return false;
    }
  }

  /// Obtient l'historique de migration d'un utilisateur
  Future<List<PricingMigration>> getMigrationHistory(String userId) async {
    try {
      final response = await _supabase
          .from('pricing_migrations_log')
          .select()
          .eq('user_id', userId)
          .order('migration_date', ascending: false);

      return (response as List)
          .map((json) => PricingMigration.fromJson(json))
          .toList();
    } catch (e) {
      debugPrint('❌ Erreur historique migration: $e');
      return [];
    }
  }

  /// Helpers privés
  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  void _setError(String? error) {
    _error = error;
    notifyListeners();
  }
}

/// Modèle pour un plan de pricing 2026
class PricingPlan2026 {
  final String planCode;
  final String planName;
  final String planDescription;
  final double priceMonthly;
  final double priceYearly;
  final double priceMonthlyHt;
  final double priceYearlyHt;
  final double vatRate;
  final int maxUsers;
  final int maxClients;
  final int maxDocuments;
  final int maxStorageGb;
  final int aiTokensMonthly;
  final String supportLevel;
  final List<String> includedModules;
  final List<String> features;
  final bool isActive;
  final int displayOrder;

  PricingPlan2026({
    required this.planCode,
    required this.planName,
    required this.planDescription,
    required this.priceMonthly,
    required this.priceYearly,
    required this.priceMonthlyHt,
    required this.priceYearlyHt,
    required this.vatRate,
    required this.maxUsers,
    required this.maxClients,
    required this.maxDocuments,
    required this.maxStorageGb,
    required this.aiTokensMonthly,
    required this.supportLevel,
    required this.includedModules,
    required this.features,
    required this.isActive,
    required this.displayOrder,
  });

  factory PricingPlan2026.fromJson(Map<String, dynamic> json) {
    return PricingPlan2026(
      planCode: json['plan_code'] ?? '',
      planName: json['plan_name'] ?? '',
      planDescription: json['plan_description'] ?? '',
      priceMonthly: (json['price_monthly'] ?? 0).toDouble(),
      priceYearly: (json['price_yearly'] ?? 0).toDouble(),
      priceMonthlyHt: (json['price_monthly_ht'] ?? 0).toDouble(),
      priceYearlyHt: (json['price_yearly_ht'] ?? 0).toDouble(),
      vatRate: (json['vat_rate'] ?? 0.20).toDouble(),
      maxUsers: json['max_users'] ?? 0,
      maxClients: json['max_clients'] ?? 0,
      maxDocuments: json['max_documents'] ?? 0,
      maxStorageGb: json['max_storage_gb'] ?? 0,
      aiTokensMonthly: json['ai_tokens_monthly'] ?? 0,
      supportLevel: json['support_level'] ?? 'community',
      includedModules: List<String>.from(json['included_modules'] ?? []),
      features: List<String>.from(json['features'] ?? []),
      isActive: json['is_active'] ?? false,
      displayOrder: json['display_order'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'plan_code': planCode,
      'plan_name': planName,
      'plan_description': planDescription,
      'price_monthly': priceMonthly,
      'price_yearly': priceYearly,
      'price_monthly_ht': priceMonthlyHt,
      'price_yearly_ht': priceYearlyHt,
      'vat_rate': vatRate,
      'max_users': maxUsers,
      'max_clients': maxClients,
      'max_documents': maxDocuments,
      'max_storage_gb': maxStorageGb,
      'ai_tokens_monthly': aiTokensMonthly,
      'support_level': supportLevel,
      'included_modules': includedModules,
      'features': features,
      'is_active': isActive,
      'display_order': displayOrder,
    };
  }

  /// Vérifie si le plan a une limite
  bool get hasUserLimit => maxUsers > 0;
  bool get hasClientLimit => maxClients > 0;
  bool get hasDocumentLimit => maxDocuments > 0;
  bool get hasTokenLimit => aiTokensMonthly > 0;

  /// Calcul des économies annuelles
  double get yearlySavings => (priceMonthly * 12) - priceYearly;
  double get yearlySavingsPercent => yearlySavings / (priceMonthly * 12) * 100;

  /// Formatage des prix
  String get formattedPriceMonthly => '${priceMonthly.toStringAsFixed(0)}€';
  String get formattedPriceYearly => '${priceYearly.toStringAsFixed(0)}€';

  /// Niveau de support formaté
  String get formattedSupportLevel {
    switch (supportLevel) {
      case 'community':
        return 'Communautaire';
      case 'email':
        return 'Email';
      case 'priority':
        return 'Prioritaire';
      case 'phone':
        return 'Téléphonique';
      case 'dedicated':
        return 'Dédié';
      case 'premium_24_7':
        return 'Premium 24/7';
      default:
        return supportLevel;
    }
  }
}

/// Modèle pour un add-on 2026
class PricingAddon2026 {
  final String id;
  final String addonCode;
  final String addonName;
  final String addonDescription;
  final String category;
  final double priceMonthlyTtc;
  final double priceMonthlyHt;
  final double vatRate;
  final bool isActive;
  final Map<String, dynamic> metadata;

  PricingAddon2026({
    required this.id,
    required this.addonCode,
    required this.addonName,
    required this.addonDescription,
    required this.category,
    required this.priceMonthlyTtc,
    required this.priceMonthlyHt,
    required this.vatRate,
    required this.isActive,
    required this.metadata,
  });

  factory PricingAddon2026.fromJson(Map<String, dynamic> json) {
    return PricingAddon2026(
      id: json['id'] ?? '',
      addonCode: json['addon_code'] ?? '',
      addonName: json['addon_name'] ?? '',
      addonDescription: json['addon_description'] ?? '',
      category: json['category'] ?? '',
      priceMonthlyTtc: (json['price_monthly_ttc'] ?? 0).toDouble(),
      priceMonthlyHt: (json['price_monthly_ht'] ?? 0).toDouble(),
      vatRate: (json['vat_rate'] ?? 0.20).toDouble(),
      isActive: json['is_active'] ?? false,
      metadata: json['metadata'] ?? {},
    );
  }

  String get formattedPrice => '${priceMonthlyTtc.toStringAsFixed(2)}€';
  String get formattedCategory {
    switch (category) {
      case 'modules':
        return 'Modules';
      case 'ai':
        return 'Intelligence Artificielle';
      case 'storage':
        return 'Stockage';
      case 'support':
        return 'Support';
      default:
        return category;
    }
  }
}

/// Modèle pour le calcul de prix
class PricingCalculation {
  final String planCode;
  final String billingCycle;
  final double basePriceTtc;
  final double addonsPriceTtc;
  final double totalPriceTtc;
  final String currency;
  final bool vatIncluded;
  final int usersCount;

  PricingCalculation({
    required this.planCode,
    required this.billingCycle,
    required this.basePriceTtc,
    required this.addonsPriceTtc,
    required this.totalPriceTtc,
    required this.currency,
    required this.vatIncluded,
    required this.usersCount,
  });

  factory PricingCalculation.fromJson(Map<String, dynamic> json) {
    return PricingCalculation(
      planCode: json['plan_code'] ?? '',
      billingCycle: json['billing_cycle'] ?? 'monthly',
      basePriceTtc: (json['base_price_ttc'] ?? 0).toDouble(),
      addonsPriceTtc: (json['addons_price_ttc'] ?? 0).toDouble(),
      totalPriceTtc: (json['total_price_ttc'] ?? 0).toDouble(),
      currency: json['currency'] ?? 'EUR',
      vatIncluded: json['vat_included'] ?? true,
      usersCount: json['users_count'] ?? 1,
    );
  }

  String get formattedTotal => '${totalPriceTtc.toStringAsFixed(2)}€';
  String get formattedBase => '${basePriceTtc.toStringAsFixed(2)}€';
  String get formattedAddons => '${addonsPriceTtc.toStringAsFixed(2)}€';
}

/// Modèle pour la comparaison des plans
class PlanComparison {
  final PricingPlan2026 plan;
  final bool isPopular;
  final double savings;
  final double pricePerUser;

  PlanComparison({
    required this.plan,
    required this.isPopular,
    required this.savings,
    required this.pricePerUser,
  });
}

/// Modèle pour l'historique de migration
class PricingMigration {
  final String id;
  final String migrationVersion;
  final DateTime migrationDate;
  final String userId;
  final String? oldPlanCode;
  final String newPlanCode;
  final String migrationType;
  final String? notes;
  final Map<String, dynamic> metadata;

  PricingMigration({
    required this.id,
    required this.migrationVersion,
    required this.migrationDate,
    required this.userId,
    this.oldPlanCode,
    required this.newPlanCode,
    required this.migrationType,
    this.notes,
    required this.metadata,
  });

  factory PricingMigration.fromJson(Map<String, dynamic> json) {
    return PricingMigration(
      id: json['id'] ?? '',
      migrationVersion: json['migration_version'] ?? '',
      migrationDate: DateTime.parse(json['migration_date']),
      userId: json['user_id'] ?? '',
      oldPlanCode: json['old_plan_code'],
      newPlanCode: json['new_plan_code'] ?? '',
      migrationType: json['migration_type'] ?? '',
      notes: json['notes'],
      metadata: json['metadata'] ?? {},
    );
  }
}
