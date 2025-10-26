import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:oasis/modules/module_demo_data.dart';
import 'package:oasis/providers/auth_provider.dart';
import 'package:oasis/services/supabase_service.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

// State
final marketplaceFilterProvider = StateProvider<String?>((ref) => null);
final marketplaceSearchProvider = StateProvider<String>((ref) => '');
final marketplaceDemoCartProvider =
    StateProvider<List<String>>((ref) => const []);

// Data provider (demo vs. real)
final modulesListProvider =
    FutureProvider<List<Map<String, dynamic>>>((ref) async {
  final category = ref.watch(marketplaceFilterProvider);
  final search = ref.watch(marketplaceSearchProvider);
  final client = SupabaseService.clientOrNull;

  // Demo mode: return static data
  if (client == null) {
    return ModuleDemoData.marketplaceModules(
      category: category,
      search: search,
    );
  }

  // Real mode: query DB
  try {
    final response = await client
        .from('modules')
        .select('code, name, kind, price_cents, description, metadata')
        .order('name');

    final modules = (response as List).map((module) {
      final metadata = module['metadata'] as Map<String, dynamic>? ?? {};
      final moduleCategory = metadata['category'] as String? ?? 'Autre';

      return {
        'key': module['code'] as String,
        'label': module['name'] as String,
        'category': moduleCategory,
        'is_freemium': (module['price_cents'] as int? ?? 0) == 0,
        'pricing_tier':
            (module['price_cents'] as int? ?? 0) == 0 ? 'free' : 'single',
        'price_cents': module['price_cents'] as int? ?? 0,
        'description': module['description'] as String? ?? '',
      };
    }).toList();

    var filtered = modules;
    if (category != null && category.isNotEmpty) {
      filtered = modules.where((m) => m['category'] == category).toList();
    }
    if (search.isNotEmpty) {
      filtered = filtered.where((m) {
        final label = (m['label'] as String).toLowerCase();
        final key = (m['key'] as String).toLowerCase();
        final searchLower = search.toLowerCase();
        return label.contains(searchLower) || key.contains(searchLower);
      }).toList();
    }
    return filtered;
  } catch (e) {
    debugPrint('[modulesListProvider] Error loading modules: $e');
    return ModuleDemoData.marketplaceModules(
      category: category,
      search: search,
    );
  }
});

class MarketplacePlusPage extends ConsumerWidget {
  const MarketplacePlusPage({super.key});

  static const categories = [
    'Commerce & Vente',
    'Stock & Logistique',
    'Finance & Comptabilite',
    'Restauration & Hotellerie',
    'Intelligence Artificielle',
    'Administration & Autogestion',
    'Ressources Humaines',
    'Reporting & BI',
    'Juridique & Securite',
    'E-Commerce & API',
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final modules = ref.watch(modulesListProvider);
    final filter = ref.watch(marketplaceFilterProvider);
    final colorScheme = Theme.of(context).colorScheme;
    final isSimulated = SupabaseService.clientOrNull == null;
    final isShort = MediaQuery.sizeOf(context).height <= 800;

    return SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Action rapide à droite (panier)
          Align(
            alignment: Alignment.centerRight,
            child: Padding(
              padding: EdgeInsets.only(top: isShort ? 8 : 12, right: 12),
              child: Tooltip(
                message: 'Consulter le récapitulatif du panier modules',
                child: IconButton(
                  icon: const Icon(Icons.shopping_cart_checkout_outlined),
                  onPressed: () async {
                    final client = SupabaseService.clientOrNull;
                    if (client == null) {
                      final items = ref.read(marketplaceDemoCartProvider);
                      final total = ModuleDemoData.computeCartTotal(items);
                      if (!context.mounted) return;
                      _showStatusBar(
                        context,
                        items.isEmpty
                            ? 'Panier démo vide – ajoutez des modules pour simuler un achat.'
                            : 'Total panier (démo) : ${total.toStringAsFixed(2)} EUR',
                        colorScheme.secondary,
                      );
                      return;
                    }
                    final response = await client.functions.invoke(
                      'cart_pricing_v2',
                      method: HttpMethod.get,
                    );
                    final data = response.data as Map;
                    final total = (data['total_eur'] as num?) ?? 0;
                    if (!context.mounted) return;
                    _showStatusBar(
                      context,
                      'Total panier actuel : ${total.toStringAsFixed(2)} EUR',
                      colorScheme.primary,
                    );
                  },
                ),
              ),
            ),
          ),

          _MarketplaceHeader(
            filter: filter,
            onFilterChanged: (value) =>
                ref.read(marketplaceFilterProvider.notifier).state = value,
            onQueryChanged: (value) =>
                ref.read(marketplaceSearchProvider.notifier).state = value,
          ),
          SizedBox(height: isShort ? 8 : 16),

          Expanded(
            child: modules.when(
              data: (items) {
                if (items.isEmpty) {
                  return const _EmptyMarketplaceView();
                }
                return _ModuleGrid(
                  modules: items,
                  isSimulated: isSimulated,
                  onAddToCart: (moduleKey) =>
                      _handleAddToCart(context, ref, moduleKey),
                  onActivate: (moduleKey) =>
                      _handleActivation(context, ref, moduleKey),
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, _) => _ErrorView(message: error.toString()),
            ),
          ),

          _CartSummaryBar(isSimulated: isSimulated),
        ],
      ),
    );
  }

  Future<void> _handleActivation(
    BuildContext context,
    WidgetRef ref,
    String moduleKey,
  ) async {
    final client = SupabaseService.clientOrNull;
    if (client == null) {
      final items = ref.read(marketplaceDemoCartProvider);
      if (!items.contains(moduleKey)) {
        ref.read(marketplaceDemoCartProvider.notifier).state = [
          ...items,
          moduleKey,
        ];
      }
      if (!context.mounted) return;
      _showStatusBar(
        context,
        'Module $moduleKey marqué comme activé (démo).',
        Theme.of(context).colorScheme.secondary,
      );
      return;
    }

    try {
      final auth = ref.read(authControllerProvider);
      final orgId = auth?.orgId;
      if (orgId == null) {
        if (!context.mounted) return;
        _showStatusBar(
          context,
          "Organisation introuvable pour l'activation.",
          Theme.of(context).colorScheme.error,
        );
        return;
      }
      await client.functions.invoke(
        'marketplace_activate',
        body: {
          'orgId': orgId,
          'moduleCode': moduleKey,
          'action': 'activate',
        },
      );
      if (!context.mounted) return;
      _showStatusBar(
        context,
        'Module $moduleKey activé avec succès.',
        Theme.of(context).colorScheme.primary,
      );
    } catch (error) {
      if (!context.mounted) return;
      _showStatusBar(
        context,
        'Activation impossible : $error',
        Theme.of(context).colorScheme.error,
      );
    }
  }

  Future<void> _handleAddToCart(
    BuildContext context,
    WidgetRef ref,
    String moduleKey,
  ) async {
    debugPrint('[_handleAddToCart] Adding module: $moduleKey');
    final client = SupabaseService.clientOrNull;
    final colorScheme = Theme.of(context).colorScheme;
    if (client == null) {
      final current = ref.read(marketplaceDemoCartProvider);
      if (current.contains(moduleKey)) {
        if (!context.mounted) return;
        _showStatusBar(
          context,
          'Module déjà présent dans le panier démo.',
          colorScheme.secondary,
        );
        return;
      }
      final updated = [...current, moduleKey];
      ref.read(marketplaceDemoCartProvider.notifier).state = updated;
      final total = ModuleDemoData.computeCartTotal(updated).toStringAsFixed(2);
      if (!context.mounted) return;
      _showStatusBar(
        context,
        'Ajout démo confirmé. Total : $total EUR',
        colorScheme.secondary,
      );
      return;
    }

    final latestCart = await client
        .from('modules_cart')
        .select('id, items')
        .order('created_at', ascending: false)
        .limit(1)
        .maybeSingle();

    var items = <dynamic>[];
    String? cartId;
    if (latestCart != null) {
      cartId = latestCart['id'] as String?;
      items = (latestCart['items'] as List?)?.toList() ?? [];
    }

    if (!items.contains(moduleKey)) {
      items.add(moduleKey);
    }

    final auth = ref.read(authControllerProvider);
    final orgId = auth?.orgId;

    if (cartId == null) {
      await client.from('modules_cart').insert({
        'items': items,
        'company_id': orgId,
      });
    } else {
      await client.from('modules_cart').update({
        'items': items,
        'updated_at': DateTime.now().toIso8601String(),
      }).eq('id', cartId);
    }

    final pricing = await client.functions
        .invoke('cart_pricing_v2', body: {'items': items});
    final total = (pricing.data as Map)['total_eur'];

    if (!context.mounted) return;
    _showStatusBar(
      context,
      'Ajouté au pack. Total actuel : $total EUR',
      colorScheme.primary,
    );
  }
}

class _MarketplaceHeader extends ConsumerWidget {
  const _MarketplaceHeader({
    required this.filter,
    required this.onFilterChanged,
    required this.onQueryChanged,
  });

  final String? filter;
  final ValueChanged<String?> onFilterChanged;
  final ValueChanged<String> onQueryChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colorScheme = Theme.of(context).colorScheme;
    final isShort = MediaQuery.sizeOf(context).height <= 800;
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 20, vertical: isShort ? 8 : 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Accélérez votre croissance avec Oasis Plus',
                      style: (isShort
                              ? Theme.of(context).textTheme.titleMedium
                              : Theme.of(context).textTheme.headlineSmall)
                          ?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    if (!isShort) ...[
                      const SizedBox(height: 6),
                      Text(
                        'Activez des modules prêts à l’emploi : vente, finance, IA, logistique... Chaque module est compatible multi-tenant et s’intègre automatiquement à votre organisation.',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 16),
              Tooltip(
                message: 'Contactez-nous pour un accompagnement personnalisé',
                child: FilledButton.icon(
                  onPressed: () => _showStatusBar(
                    context,
                    'Support Oasis : support@oasis.app',
                    colorScheme.primary,
                  ),
                  icon: const Icon(Icons.headset_mic_outlined),
                  label: const Text('Parler à un expert'),
                ),
              ),
            ],
          ),
          SizedBox(height: isShort ? 12 : 24),
          Row(
            children: [
              Expanded(
                child: TextField(
                  decoration: const InputDecoration(
                    hintText: 'Rechercher un module (ex. facturation, IA...)',
                    prefixIcon: Icon(Icons.search),
                  ),
                  onChanged: onQueryChanged,
                ),
              ),
              const SizedBox(width: 16),
              DropdownButton<String?>(
                value: filter,
                hint: const Text('Catégorie'),
                borderRadius: BorderRadius.circular(14),
                onChanged: onFilterChanged,
                items: <String?>[null, ...MarketplacePlusPage.categories]
                    .map(
                      (category) => DropdownMenuItem<String?>(
                        value: category,
                        child: Text(category ?? 'Toutes les catégories'),
                      ),
                    )
                    .toList(),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ModuleGrid extends StatelessWidget {
  const _ModuleGrid({
    required this.modules,
    required this.isSimulated,
    required this.onAddToCart,
    required this.onActivate,
  });

  final List<Map<String, dynamic>> modules;
  final bool isSimulated;
  final ValueChanged<String> onAddToCart;
  final ValueChanged<String> onActivate;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final isShort = MediaQuery.sizeOf(context).height <= 800;
        final crossAxisCount = width >= 1320
            ? 3
            : width >= 860
                ? 2
                : 1;
        final childAspectRatio = isShort
            ? (crossAxisCount == 1 ? 16 / 8 : 5 / 3)
            : (crossAxisCount == 1 ? 16 / 10 : 4 / 3);

        return GridView.builder(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: crossAxisCount,
            crossAxisSpacing: 20,
            mainAxisSpacing: 20,
            childAspectRatio: childAspectRatio,
          ),
          itemCount: modules.length,
          itemBuilder: (context, index) {
            final module = modules[index];
            return _ModuleCard(
              module: module,
              isSimulated: isSimulated,
              onAddToCart: onAddToCart,
              onActivate: onActivate,
            );
          },
        );
      },
    );
  }
}

class _ModuleCard extends StatelessWidget {
  const _ModuleCard({
    required this.module,
    required this.isSimulated,
    required this.onAddToCart,
    required this.onActivate,
  });

  final Map<String, dynamic> module;
  final bool isSimulated;
  final ValueChanged<String> onAddToCart;
  final ValueChanged<String> onActivate;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final isShort = MediaQuery.sizeOf(context).height <= 800;
    final isFreemium = (module['is_freemium'] as bool?) ?? false;
    final label = (module['label'] ?? 'Module') as String;
    final moduleKey = (module['key'] ?? '') as String;
    final category = module['category']?.toString() ?? 'Sans catégorie';
    final pricing = isFreemium ? 'Freemium' : 'Premium - 10 €/mois';

    final description = module['description']?.toString().isNotEmpty == true
        ? module['description'].toString()
        : _moduleDescription(moduleKey);

    return Card(
      child: Padding(
        padding: EdgeInsets.all(isShort ? 16 : 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CircleAvatar(
                  radius: 24,
                  backgroundColor: colorScheme.secondaryContainer,
                  child: Icon(
                    isFreemium
                        ? Icons.star_outline
                        : Icons.workspace_premium_outlined,
                    color: colorScheme.onSecondaryContainer,
                  ),
                ),
                const SizedBox(width: 20),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        label,
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          _MarketplaceBadge(
                              text: pricing, isFreemium: isFreemium),
                          const SizedBox(width: 8),
                          _MarketplaceBadge(
                            text: category,
                            isFreemium: true,
                            tone: colorScheme.secondary,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              description,
              style: Theme.of(context).textTheme.bodyMedium,
              maxLines: isShort ? 3 : 5,
              overflow: TextOverflow.ellipsis,
              softWrap: true,
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 12,
              runSpacing: 8,
              children: [
                Tooltip(
                  message:
                      'Activation immédiate dans votre organisation Oasis.',
                  child: FilledButton.icon(
                    onPressed:
                        moduleKey.isEmpty ? null : () => onActivate(moduleKey),
                    icon: const Icon(Icons.flash_on_outlined),
                    label: const Text('Activer maintenant'),
                  ),
                ),
                if (!isFreemium)
                  Tooltip(
                    message: isSimulated
                        ? 'Ajout démo – simuler un panier avant activation.'
                        : 'Ajouter au pack pour bénéficier du tarif dégressif.',
                    child: OutlinedButton.icon(
                      onPressed: moduleKey.isEmpty
                          ? null
                          : () => onAddToCart(moduleKey),
                      icon: const Icon(Icons.add_shopping_cart_outlined),
                      label: const Text('Ajouter au pack'),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  String _moduleDescription(String moduleKey) {
    switch (moduleKey) {
      case 'pos':
        return 'Gestion complète des points de vente : commandes, encaissements omnicanal, inventaires synchronisés.';
      case 'invoicing':
        return 'Facturation automatisée, rappels d’échéance et synchronisation comptable en un clic.';
      case 'inventory':
        return 'Suivi des stocks en temps réel avec alertes intelligentes et logistique multi-entrepôts.';
      case 'ai_copilot':
        return 'Assistant IA connecté à vos données pour générer rapports, prévisions et automatisations.';
      default:
        return 'Module Oasis prêt à être activé. Compatible multi-tenant, sécurisé et interconnecté aux autres briques.';
    }
  }
}

class _CartSummaryBar extends ConsumerWidget {
  const _CartSummaryBar({required this.isSimulated});

  final bool isSimulated;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colorScheme = Theme.of(context).colorScheme;
    final cartItems = ref.watch(marketplaceDemoCartProvider);
    final isShort = MediaQuery.sizeOf(context).height <= 800;

    Future<void> handleCheckout() async {
      final client = SupabaseService.clientOrNull;
      if (client == null) {
        if (cartItems.isEmpty) {
          if (!context.mounted) return;
          _showStatusBar(
            context,
            'Aucun module dans le panier démo.',
            colorScheme.secondary,
          );
          return;
        }
        final total =
            ModuleDemoData.computeCartTotal(cartItems).toStringAsFixed(2);
        ref.read(marketplaceDemoCartProvider.notifier).state = const [];
        if (!context.mounted) return;
        _showStatusBar(
          context,
          'Achat démo validé. Total : $total EUR',
          colorScheme.secondary,
        );
        return;
      }

      final latestCart = await client
          .from('modules_cart')
          .select('items')
          .order('created_at', ascending: false)
          .limit(1)
          .maybeSingle();

      final items = (latestCart?['items'] as List?) ?? [];

      try {
        final auth = ref.read(authControllerProvider);
        final orgId = auth?.orgId;
        final response = await client.functions.invoke('checkout_modules_v2',
            body: {'items': items, 'orgId': orgId});

        final responseMap =
            (response.data as Map?)?.cast<String, dynamic>() ?? const {};
        final status = responseMap['status']?.toString().toLowerCase();
        final success = status == 'ok' ||
            responseMap['ok'] == true ||
            status == 'checkout-ready';

        if (!context.mounted) return;
        _showStatusBar(
          context,
          success
              ? 'Paiement validé et modules activés.'
              : 'Échec du paiement, merci de réessayer.',
          success ? colorScheme.primary : colorScheme.error,
        );
      } catch (error) {
        if (!context.mounted) return;
        _showStatusBar(
          context,
          'Service checkout indisponible: $error',
          colorScheme.error,
        );
      }
    }

    final subtitle = isSimulated
        ? 'Mode démo actif – prix indicatifs, aucune facturation réelle.'
        : 'Pack de 6 modules = 50 € / mois, sinon 10 € / module.';

    final trailing = isSimulated
        ? Text(
            'Total démo : ${ModuleDemoData.computeCartTotal(cartItems).toStringAsFixed(2)} €',
            style: Theme.of(context).textTheme.titleMedium,
          )
        : const Text('Total calculé après ajout au panier.');

    return Padding(
      padding: EdgeInsets.fromLTRB(20, 0, 20, isShort ? 8 : 24),
      child: Card(
        child: Padding(
          padding:
              EdgeInsets.symmetric(horizontal: 16, vertical: isShort ? 8 : 16),
          child: Row(
            children: [
              Icon(Icons.workspace_premium_outlined,
                  color: colorScheme.primary),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Optimisez vos coûts modules',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                    SizedBox(height: isShort ? 2 : 4),
                    Text(subtitle),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              trailing,
              const SizedBox(width: 16),
              FilledButton.icon(
                onPressed: handleCheckout,
                icon: const Icon(Icons.check_circle_outline),
                label:
                    Text(isSimulated ? 'Valider (démo)' : 'Finaliser l’achat'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MarketplaceBadge extends StatelessWidget {
  const _MarketplaceBadge({
    required this.text,
    required this.isFreemium,
    this.tone,
  });

  final String text;
  final bool isFreemium;
  final Color? tone;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final background = tone ??
        (isFreemium
            ? colorScheme.tertiaryContainer
            : colorScheme.primaryContainer);
    final foreground = tone != null
        ? colorScheme.onSecondary
        : (isFreemium ? colorScheme.tertiary : colorScheme.primary);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: background.withOpacity(0.9),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        text,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
              fontWeight: FontWeight.w600,
              color: foreground,
              letterSpacing: 0.3,
            ),
      ),
    );
  }
}

class _EmptyMarketplaceView extends StatelessWidget {
  const _EmptyMarketplaceView();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.search_off_outlined, size: 64),
          const SizedBox(height: 16),
          Text(
            'Aucun module ne correspond à vos filtres.',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          Text(
            'Essayez une autre recherche ou élargissez la catégorie.',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ],
      ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  const _ErrorView({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, size: 56),
            const SizedBox(height: 12),
            Text(
              'Impossible de charger la marketplace',
              style: theme.textTheme.titleMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 6),
            Text(
              message,
              style: theme.textTheme.bodySmall,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

void _showStatusBar(BuildContext context, String message, Color color) {
  final messenger = ScaffoldMessenger.of(context);
  messenger.clearSnackBars();
  messenger.showSnackBar(
    SnackBar(
      content: Text(message),
      backgroundColor: color.withValues(alpha: 0.92),
      showCloseIcon: true,
    ),
  );
}
