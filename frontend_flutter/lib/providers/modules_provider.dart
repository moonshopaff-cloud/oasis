import 'package:flutter/foundation.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:oasis/providers/auth_provider.dart';
import 'package:oasis/services/supabase_service.dart';

final modulesProvider = FutureProvider<List<ModuleSummary>>((ref) async {
  final auth = ref.watch(authControllerProvider);
  if (auth == null) {
    debugPrint('[modulesProvider] auth is null, returning empty list');
    return const [];
  }

  debugPrint(
      '[modulesProvider] auth loaded: userId=${auth.userId}, orgId=${auth.orgId}');

  if (SupabaseService.isSimulated) {
    debugPrint('[modulesProvider] Using simulated mode');
    return const [
      ModuleSummary(
        code: 'org_identity',
        name: 'Identite & Organisations',
        description: "Gestion de l'organisation",
        pricePerMonth: 0,
        active: true,
        kind: 'core',
      ),
      ModuleSummary(
        code: 'catalog_basic',
        name: 'Catalogue Basic',
        description: 'Produits et services',
        pricePerMonth: 0,
        active: true,
        kind: 'core',
      ),
      ModuleSummary(
        code: 'crm_basic',
        name: 'CRM Basic',
        description: 'Gestion des clients',
        pricePerMonth: 0,
        active: true,
        kind: 'core',
      ),
      ModuleSummary(
        code: 'ia_assist',
        name: 'IA Assist',
        description: 'Automatisations IA locales',
        pricePerMonth: 50,
        active: false,
        kind: 'micro',
      ),
    ];
  }

  final client = SupabaseService.clientOrNull;
  if (client == null) {
    debugPrint('[modulesProvider] client is null, returning empty list');
    return const [];
  }

  if (auth.orgId == null) {
    debugPrint('[modulesProvider] ERROR: orgId is null! Cannot load modules.');
    return const [];
  }

  debugPrint('[modulesProvider] Loading modules for orgId=${auth.orgId}...');

  final modules = SupabaseService.dataList(
    await client
        .from('modules')
        .select('id, code, name, description, price_cents, kind, metadata'),
  );

  debugPrint(
      '[modulesProvider] Loaded ${modules.length} modules from database');

  final activations = SupabaseService.dataList(
    await client
        .from('organisation_modules')
        .select('module_id, status')
        .eq('org_id', auth.orgId!),
  );

  debugPrint(
      '[modulesProvider] Loaded ${activations.length} activations for org');

  final activeMap = <String, bool>{
    for (final row in activations)
      row['module_id'] as String: (row['status'] == 'active')
  };

  return modules.map((module) {
    final metadata = module['metadata'] as Map<String, dynamic>?;
    final moduleId = module['id'] as String;
    return ModuleSummary(
      code: module['code'] as String,
      name: module['name'] as String? ?? '',
      description: module['description'] as String? ?? '',
      pricePerMonth: ((module['price_cents'] as num? ?? 0) / 100).toDouble(),
      active: activeMap[moduleId] ?? false,
      kind: module['kind'] as String? ?? 'core',
      metadata: metadata,
    );
  }).toList();
});

class ModuleSummary {
  const ModuleSummary({
    required this.code,
    required this.name,
    required this.description,
    required this.pricePerMonth,
    required this.active,
    required this.kind,
    this.metadata,
  });

  final String code;
  final String name;
  final String description;
  final double pricePerMonth;
  final bool active;
  final String kind;
  final Map<String, dynamic>? metadata;
}
