import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:oasis/i18n/simple_i18n.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

final _client = Supabase.instance.client;

final _modulesCatalogProvider =
    FutureProvider.autoDispose<List<MarketplaceModule>>((ref) async {
  final response = await _client
      .from('modules_catalog')
      .select()
      .eq('is_active', true)
      .order('category', ascending: true)
      .order('name', ascending: true);

  return (response as List<dynamic>)
      .whereType<Map<String, dynamic>>()
      .map(MarketplaceModule.fromJson)
      .toList();
});

final _activeModulesProvider =
    FutureProvider.autoDispose<Set<String>>((ref) async {
  final userId = _client.auth.currentUser?.id;
  if (userId == null) return const <String>{};

  final membership = await _client
      .from('org_members')
      .select('org_id')
      .eq('user_id', userId)
      .isFilter('deleted_at', null)
      .maybeSingle();

  final orgId = membership?['org_id'] as String?;
  if (orgId == null) {
    return const <String>{};
  }

  final response = await _client
      .from('org_modules')
      .select('module_code')
      .eq('org_id', orgId)
      .isFilter('deactivated_at', null);

  return (response as List<dynamic>)
      .map((row) => row['module_code'] as String? ?? '')
      .where((code) => code.isNotEmpty)
      .toSet();
});

class MarketplaceModule {
  const MarketplaceModule({
    required this.code,
    required this.name,
    required this.category,
    required this.kind,
    required this.priceCents,
    this.description,
    this.icon,
  });

  factory MarketplaceModule.fromJson(Map<String, dynamic> json) =>
      MarketplaceModule(
        code: json['code'] as String,
        name: json['name'] as String,
        category: json['category'] as String,
        kind: json['kind'] as String,
        priceCents: json['price_cents'] as int? ?? 0,
        description: json['description'] as String?,
        icon: json['icon'] as String?,
      );

  final String code;
  final String name;
  final String category;
  final String kind; // business, ia_skill, vertical
  final int priceCents;
  final String? description;
  final String? icon;

  static final NumberFormat _currency =
      NumberFormat.currency(locale: 'fr_FR', symbol: '\u20AC');

  String get priceLabel => _currency.format(priceCents / 100);

  Color get accentColor {
    switch (kind) {
      case 'business':
        return Colors.blue;
      case 'ia_skill':
        return Colors.purple;
      case 'vertical':
        return Colors.green;
      default:
        return Colors.grey;
    }
  }

  String kindLabel(BuildContext context) {
    switch (kind) {
      case 'business':
        return context.t('marketplace.kind.business', 'Module metier');
      case 'ia_skill':
        return context.t('marketplace.kind.ia_skill', 'Skill IA');
      case 'vertical':
        return context.t('marketplace.kind.vertical', 'Pack vertical');
      default:
        return kind;
    }
  }
}

class MarketplacePage extends ConsumerStatefulWidget {
  const MarketplacePage({super.key});

  @override
  ConsumerState<MarketplacePage> createState() => _MarketplacePageState();
}

class _MarketplacePageState extends ConsumerState<MarketplacePage> {
  String? _selectedCategory;
  String? _selectedKind;
  bool _showActiveOnly = false;
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final modulesAsync = ref.watch(_modulesCatalogProvider);
    final activeAsync = ref.watch(_activeModulesProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(context.t('marketplace.title', 'Marketplace Oasis')),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _MarketplaceHeader(
                query: _query,
                onQueryChanged: (value) =>
                    setState(() => _query = value.trimLeft()),
                showActiveOnly: _showActiveOnly,
                onToggleActive: (value) =>
                    setState(() => _showActiveOnly = value),
              ),
              const SizedBox(height: 12),
              modulesAsync.when(
                data: (modules) {
                  if (modules.isEmpty) {
                    return Expanded(
                      child: Center(
                        child: Text(
                          context.t(
                            'marketplace.empty',
                            'Aucun module disponible pour le moment.',
                          ),
                        ),
                      ),
                    );
                  }

                  final categories = {
                    for (final module in modules) module.category
                  }.toList()
                    ..sort();

                  final kinds = <String?>[
                    null,
                    ...{for (final module in modules) module.kind}..toList()
                  ];

                  final filtered = _applyFilters(
                    modules: modules,
                    activeCodes: activeAsync.value ?? const <String>{},
                  );

                  return Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _FiltersRibbon(
                          categories: categories,
                          kinds: kinds,
                          selectedCategory: _selectedCategory,
                          selectedKind: _selectedKind,
                          onCategoryChanged: (value) =>
                              setState(() => _selectedCategory = value),
                          onKindChanged: (value) =>
                              setState(() => _selectedKind = value),
                        ),
                        const SizedBox(height: 16),
                        Expanded(
                          child: _ModulesGrid(
                            modules: filtered,
                            activeCodes: activeAsync.value ?? const <String>{},
                            onActivate: _activateModule,
                            onDetails: _showModuleDetails,
                          ),
                        ),
                      ],
                    ),
                  );
                },
                loading: () => const Expanded(
                  child: Center(child: CircularProgressIndicator()),
                ),
                error: (error, _) => Expanded(
                  child: Center(
                    child: Text(
                      context.t(
                        'marketplace.error',
                        'Impossible de charger le catalogue: $error',
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  List<MarketplaceModule> _applyFilters({
    required List<MarketplaceModule> modules,
    required Set<String> activeCodes,
  }) {
    return modules.where((module) {
      if (_selectedCategory != null &&
          module.category != _selectedCategory) {
        return false;
      }
      if (_selectedKind != null && module.kind != _selectedKind) {
        return false;
      }
      if (_showActiveOnly && !activeCodes.contains(module.code)) {
        return false;
      }
      if (_query.isNotEmpty) {
        final lower = _query.toLowerCase();
        final nameMatch = module.name.toLowerCase().contains(lower);
        final descriptionMatch =
            module.description?.toLowerCase().contains(lower) ?? false;
        if (!nameMatch && !descriptionMatch) {
          return false;
        }
      }
      return true;
    }).toList();
  }

  Future<void> _activateModule(MarketplaceModule module) async {
    final userId = _client.auth.currentUser?.id;
    if (userId == null || !mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            context.t(
              'marketplace.login_required',
              'Connectez-vous pour activer un module.',
            ),
          ),
        ),
      );
      return;
    }

    final membership = await _client
        .from('org_members')
        .select('org_id')
        .eq('user_id', userId)
        .isFilter('deleted_at', null)
        .maybeSingle();

    if (!mounted) return;

    final orgId = membership?['org_id'] as String?;
    if (orgId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            context.t(
              'marketplace.no_org',
              'Organisation introuvable pour cet utilisateur.',
            ),
          ),
        ),
      );
      return;
    }

    final activeCodes = ref.read(_activeModulesProvider).value ?? const <String>{};
    if (activeCodes.contains(module.code)) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            context.t(
              'marketplace.already_active',
              '${module.name} est deja actif.',
            ),
          ),
        ),
      );
      return;
    }

    final scaffoldMessenger = ScaffoldMessenger.of(context);
    bool success = false;

    try {
      final response = await _client.functions.invoke(
        'checkout_modules_v2',
        body: {'module_code': module.code},
      );
      if (!mounted) return;
      final data = response.data;
      success = data is Map && data['ok'] == true;
    } catch (_) {
      success = false;
    }

    if (!success) {
      final insert = await _client.from('org_modules').upsert({
        'org_id': orgId,
        'module_code': module.code,
        'by_user': userId,
      });
      if (!mounted) return;
      success = insert.error == null;
    }

    if (!mounted) return;

    if (success) {
      scaffoldMessenger.showSnackBar(
        SnackBar(
          content: Text(
            context.t(
              'marketplace.activation_success',
              '${module.name} active avec succes.',
            ),
          ),
        ),
      );
      ref.invalidate(_activeModulesProvider);
    } else {
      if (!mounted) return;
      scaffoldMessenger.showSnackBar(
        SnackBar(
          content: Text(
            context.t(
              'marketplace.activation_failed',
              'Activation impossible pour ${module.name}.',
            ),
          ),
        ),
      );
    }
  }

  void _showModuleDetails(MarketplaceModule module, bool isActive) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) {
        return DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.7,
          builder: (context, scrollController) {
            return SingleChildScrollView(
              controller: scrollController,
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        module.kind == 'ia_skill'
                            ? Icons.psychology_alt_outlined
                            : Icons.extension,
                        color: module.accentColor,
                        size: 40,
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              module.name,
                              style: Theme.of(context)
                                  .textTheme
                                  .titleLarge
                                  ?.copyWith(fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              module.kindLabel(context),
                              style: Theme.of(context)
                                  .textTheme
                                  .labelLarge
                                  ?.copyWith(color: module.accentColor),
                            ),
                          ],
                        ),
                      ),
                      if (isActive)
                        Chip(
                          label: Text(
                            context.t('marketplace.active', 'Actif'),
                            style: const TextStyle(color: Colors.white),
                          ),
                          backgroundColor: Colors.green,
                        ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    module.description ??
                        context.t(
                          'marketplace.no_description',
                          'Description a venir.',
                        ),
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    context.t(
                      'marketplace.legal',
                      'Activation soumise aux CGV. Aucun remboursement apres activation.',
                    ),
                    style: Theme.of(context)
                        .textTheme
                        .bodySmall
                        ?.copyWith(color: Colors.grey[600]),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    context.t('marketplace.pricing', 'Tarification'),
                    style: Theme.of(context)
                        .textTheme
                        .titleMedium
                        ?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    module.priceLabel,
                    style: Theme.of(context)
                        .textTheme
                        .headlineSmall
                        ?.copyWith(color: module.accentColor),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}

class _MarketplaceHeader extends StatelessWidget {
  const _MarketplaceHeader({
    required this.query,
    required this.onQueryChanged,
    required this.showActiveOnly,
    required this.onToggleActive,
  });

  final String query;
  final ValueChanged<String> onQueryChanged;
  final bool showActiveOnly;
  final ValueChanged<bool> onToggleActive;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          context.t('marketplace.subtitle', 'Modules, skills IA et packs.'),
          style: Theme.of(context)
              .textTheme
              .bodyMedium
              ?.copyWith(color: Colors.grey[700]),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: TextField(
                decoration: InputDecoration(
                  prefixIcon: const Icon(Icons.search),
                  hintText: context.t(
                    'marketplace.search',
                    'Rechercher un module...',
                  ),
                ),
                onChanged: onQueryChanged,
              ),
            ),
            const SizedBox(width: 12),
            FilterChip(
              selected: showActiveOnly,
              onSelected: onToggleActive,
              label: Text(
                context.t('marketplace.active_only', 'Actifs seulement'),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _FiltersRibbon extends StatelessWidget {
  const _FiltersRibbon({
    required this.categories,
    required this.kinds,
    required this.selectedCategory,
    required this.selectedKind,
    required this.onCategoryChanged,
    required this.onKindChanged,
  });

  final List<String> categories;
  final List<String?> kinds;
  final String? selectedCategory;
  final String? selectedKind;
  final ValueChanged<String?> onCategoryChanged;
  final ValueChanged<String?> onKindChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          height: 36,
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: [
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ChoiceChip(
                  label: Text(context.t('marketplace.category_all', 'Toutes')),
                  selected: selectedCategory == null,
                  onSelected: (_) => onCategoryChanged(null),
                ),
              ),
              for (final category in categories)
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(category),
                    selected: category == selectedCategory,
                    onSelected: (_) => onCategoryChanged(category),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        DropdownButton<String?>(
          value: selectedKind,
          underline: const SizedBox.shrink(),
          items: kinds
              .map(
                (kind) => DropdownMenuItem<String?>(
                  value: kind,
                  child: Text(
                    switch (kind) {
                      'business' =>
                        context.t('marketplace.kind.business', 'Module metier'),
                      'ia_skill' =>
                        context.t('marketplace.kind.ia_skill', 'Skill IA'),
                      'vertical' =>
                        context.t('marketplace.kind.vertical', 'Pack vertical'),
                      _ => context.t('marketplace.kind.all', 'Tous les types'),
                    },
                  ),
                ),
              )
              .toList(),
          onChanged: onKindChanged,
        ),
      ],
    );
  }
}

class _ModulesGrid extends StatelessWidget {
  const _ModulesGrid({
    required this.modules,
    required this.activeCodes,
    required this.onActivate,
    required this.onDetails,
  });

  final List<MarketplaceModule> modules;
  final Set<String> activeCodes;
  final ValueChanged<MarketplaceModule> onActivate;
  final void Function(MarketplaceModule, bool) onDetails;

  @override
  Widget build(BuildContext context) {
    if (modules.isEmpty) {
      return Center(
        child: Text(
          context.t('marketplace.no_results', 'Aucun module ne correspond.'),
        ),
      );
    }

    return GridView.builder(
      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 360,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
        childAspectRatio: 0.78,
      ),
      itemCount: modules.length,
      itemBuilder: (context, index) {
        final module = modules[index];
        final isActive = activeCodes.contains(module.code);
        return _ModuleCard(
          module: module,
          isActive: isActive,
          onActivate: () => onActivate(module),
          onDetails: () => onDetails(module, isActive),
        );
      },
    );
  }
}

class _ModuleCard extends StatelessWidget {
  const _ModuleCard({
    required this.module,
    required this.isActive,
    required this.onActivate,
    required this.onDetails,
  });

  final MarketplaceModule module;
  final bool isActive;
  final VoidCallback onActivate;
  final VoidCallback onDetails;

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: 96,
            color: module.accentColor.withValues(alpha: 0.1),
            child: Center(
              child: Icon(
                module.kind == 'ia_skill'
                    ? Icons.psychology_alt_outlined
                    : Icons.extension,
                color: module.accentColor,
                size: 40,
              ),
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    module.name,
                    style: Theme.of(context)
                        .textTheme
                        .titleMedium
                        ?.copyWith(fontWeight: FontWeight.bold),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 8),
                  Chip(
                    label: Text(module.kindLabel(context)),
                    backgroundColor: module.accentColor.withValues(alpha: 0.15),
                    labelStyle:
                        TextStyle(color: module.accentColor, fontSize: 12),
                    visualDensity: VisualDensity.compact,
                  ),
                  const SizedBox(height: 8),
                  Expanded(
                    child: Text(
                      module.description ??
                          context.t('marketplace.card.no_description',
                              'Details disponibles prochainement.'),
                      style: Theme.of(context).textTheme.bodySmall,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    module.priceLabel,
                    style: Theme.of(context)
                        .textTheme
                        .titleMedium
                        ?.copyWith(color: module.accentColor),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      TextButton(
                        onPressed: onDetails,
                        child: Text(
                          context.t('marketplace.details', 'Details'),
                        ),
                      ),
                      if (isActive)
                        Chip(
                          label: Text(
                            context.t('marketplace.active', 'Actif'),
                            style: const TextStyle(color: Colors.white),
                          ),
                          backgroundColor: Colors.green,
                        )
                      else
                        ElevatedButton(
                          onPressed: onActivate,
                          child: Text(
                            context.t('marketplace.activate', 'Activer'),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
