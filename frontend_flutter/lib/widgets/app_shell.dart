import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:oasis/app_config.dart';
import 'package:oasis/providers/auth_provider.dart';
import 'package:oasis/providers/status_provider.dart';
import 'package:oasis/providers/modules_provider.dart';
import 'package:oasis/router/app_routes.dart';

class AppShell extends HookConsumerWidget {
  const AppShell({super.key, required this.state, required this.child});

  final GoRouterState state;
  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authControllerProvider);
    final location = state.uri.path;
    final statusBannerAsync = ref.watch(statusBannerProvider);
    final modulesAsync = ref.watch(modulesProvider);

    // Split nav into primary (short) and secondary (shown in "Plus" menu)
    // Build availability filter based on active modules
    final activeCodes = modulesAsync.maybeWhen(
      data: (mods) => mods.where((m) => m.active).map((m) => m.code).toSet(),
      orElse: () => <String>{},
    );
    bool isAvailable(_NavigationItem it) =>
        it.moduleCode == null || activeCodes.contains(it.moduleCode);

    final allItems = _NavigationItem.items.where(isAvailable).toList();
    final primaryItems = allItems.where((i) => i.primary).toList();
    final secondaryItems = allItems.where((i) => !i.primary).toList();
    final selected = primaryItems.indexWhere(
      (item) => location == item.path || location.startsWith('${item.path}/'),
    );

    Future<void> signOut() async {
      await ref.read(authControllerProvider.notifier).signOut();
      if (context.mounted) {
        context.go(AppRoutePath.login);
      }
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final hasBoundedHeight = constraints.maxHeight < double.infinity;
        // Use a side NavigationRail on sufficiently wide screens (>=1200px)
        // to free vertical space on laptop viewports (e.g., 1366x768).
        final useRail = hasBoundedHeight && constraints.maxWidth >= 1200;
        final isShort = hasBoundedHeight && constraints.maxHeight <= 800;
        return Scaffold(
          appBar: AppBar(
            title: const Text(AppConfig.brandName),
            // Make the app bar a bit denser on short viewports (e.g., 1366x768)
            toolbarHeight: isShort ? 48 : null,
            actions: [
              if (auth != null)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Row(
                    children: [
                      Text(auth.email,
                          style: Theme.of(context).textTheme.bodyMedium),
                      const SizedBox(width: 8),
                      FilledButton.tonalIcon(
                        onPressed: signOut,
                        icon: const Icon(Icons.logout),
                        label: const Text('Deconnexion'),
                      ),
                    ],
                  ),
                ),
            ],
          ),
          bottomNavigationBar: useRail
              ? null
              : NavigationBarTheme(
                  data: NavigationBarThemeData(
                    height: isShort ? 56 : 72,
                    labelTextStyle: WidgetStateProperty.all(
                      Theme.of(context).textTheme.labelSmall,
                    ),
                  ),
                  child: NavigationBar(
                    selectedIndex: selected < 0 ? 0 : selected,
                    onDestinationSelected: (index) async {
                      // If user tapped the last 'Plus' item, open the secondary menu
                      final plusIndex = primaryItems
                          .length; // we append Plus after primary items
                      if (index == plusIndex) {
                        await _showMoreMenu(context, secondaryItems, (path) {
                          context.go(path);
                        });
                        return;
                      }
                      context.go(primaryItems[index].path);
                    },
                    destinations: [
                      for (final item in primaryItems)
                        NavigationDestination(
                          icon: Icon(item.icon),
                          label: item.label,
                        ),
                      // Plus menu
                      const NavigationDestination(
                        icon: Icon(Icons.more_horiz),
                        label: 'Plus',
                      ),
                    ],
                  ),
                ),
          body: Row(
            children: [
              if (useRail)
                SizedBox(
                  height: constraints.maxHeight,
                  child: NavigationRail(
                    leading: const SizedBox(height: 8),
                    destinations: [
                      for (final item in primaryItems)
                        NavigationRailDestination(
                          icon: Icon(item.icon),
                          label: Text(item.label),
                        ),
                    ],
                    trailing: Padding(
                      padding: const EdgeInsets.only(bottom: 16),
                      child: IconButton(
                        tooltip: 'Plus',
                        onPressed: () async {
                          await _showMoreMenu(context, secondaryItems, (path) {
                            context.go(path);
                          });
                        },
                        icon: const Icon(Icons.more_horiz),
                      ),
                    ),
                    selectedIndex: selected < 0 ? 0 : selected,
                    onDestinationSelected: (index) =>
                        context.go(primaryItems[index].path),
                    labelType: NavigationRailLabelType.all,
                  ),
                ),
              Expanded(
                child: Container(
                  color: Theme.of(context)
                      .colorScheme
                      .surfaceContainerHighest
                      .withValues(alpha: 0.2),
                  child: statusBannerAsync.when(
                    data: (banners) {
                      if (banners.isEmpty) {
                        // Slightly reduce vertical padding inheritance on short viewports
                        return Padding(
                          padding: EdgeInsets.only(top: isShort ? 4 : 0),
                          child: child,
                        );
                      }
                      final banner = banners.first;
                      return Column(
                        children: [
                          _StatusBannerBar(banner: banner),
                          const Divider(height: 0),
                          Expanded(
                            child: Padding(
                              padding: EdgeInsets.only(top: isShort ? 4 : 0),
                              child: child,
                            ),
                          ),
                        ],
                      );
                    },
                    loading: () => Column(
                      children: [
                        const LinearProgressIndicator(minHeight: 2),
                        Expanded(
                          child: Padding(
                            padding: EdgeInsets.only(top: isShort ? 4 : 0),
                            child: child,
                          ),
                        ),
                      ],
                    ),
                    error: (_, __) => child,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _NavigationItem {
  _NavigationItem({
    required this.path,
    required this.label,
    required this.icon,
    this.primary = false,
    this.moduleCode,
  });

  final String path;
  final String label;
  final IconData icon;
  final bool primary;
  final String? moduleCode; // if set, item requires the module to be active

  static final items = <_NavigationItem>[
    _NavigationItem(
        path: AppRoutePath.dashboard,
        label: 'Tableau de bord',
        icon: Icons.dashboard_outlined,
        primary: true),
    _NavigationItem(
        path: AppRoutePath.posDashboard,
        label: 'Point de vente',
        icon: Icons.point_of_sale_outlined,
        primary: true),
    _NavigationItem(
        path: AppRoutePath.inventoryDashboard,
        label: 'Inventaire',
        icon: Icons.inventory_outlined,
        primary: true),
    _NavigationItem(
        path: AppRoutePath.accountingDashboard,
        label: 'Comptabilité',
        icon: Icons.account_balance_outlined),
    _NavigationItem(
        path: AppRoutePath.menuDashboard,
        label: 'Menu',
        icon: Icons.restaurant_menu_outlined),
    _NavigationItem(
        path: AppRoutePath.tablesDashboard,
        label: 'Tables',
        icon: Icons.table_restaurant_outlined),
    _NavigationItem(
        path: AppRoutePath.clients,
        label: 'Clients',
        icon: Icons.people_alt_outlined,
        primary: true,
        moduleCode: 'crm_basic'),
    _NavigationItem(
        path: AppRoutePath.products,
        label: 'Catalogue',
        icon: Icons.inventory_2_outlined,
        primary: true,
        moduleCode: 'catalog_basic'),
    _NavigationItem(
        path: AppRoutePath.quotes,
        label: 'Devis',
        icon: Icons.request_quote_outlined),
    _NavigationItem(
        path: AppRoutePath.orders,
        label: 'Commandes',
        icon: Icons.receipt_long_outlined),
    _NavigationItem(
        path: AppRoutePath.invoices,
        label: 'Factures',
        icon: Icons.receipt_outlined),
    _NavigationItem(
        path: AppRoutePath.exports,
        label: 'Exports',
        icon: Icons.file_download_outlined),
    _NavigationItem(
        path: AppRoutePath.marketplace2026,
        label: 'Marketplace Plus',
        icon: Icons.apps_outlined,
        primary: true),
    // Analytics
    _NavigationItem(
        path: AppRoutePath.analyticsUsage,
        label: 'Analytics',
        icon: Icons.query_stats_outlined,
        primary: true),
    _NavigationItem(
        path: AppRoutePath.analyticsFinancial,
        label: 'Analytics Financier',
        icon: Icons.stacked_line_chart_outlined),
    _NavigationItem(
        path: AppRoutePath.analyticsCustom,
        label: 'Analytics Personnalisé',
        icon: Icons.tune_outlined),
    _NavigationItem(
        path: AppRoutePath.changelog,
        label: 'Nouveautes',
        icon: Icons.campaign_outlined),
    _NavigationItem(
        path: AppRoutePath.status,
        label: 'Statut',
        icon: Icons.health_and_safety_outlined),
    _NavigationItem(
        path: AppRoutePath.support,
        label: 'Support',
        icon: Icons.help_center_outlined),
    _NavigationItem(
        path: AppRoutePath.account2026,
        label: 'Mon compte',
        icon: Icons.person_outline,
        primary: true),
    _NavigationItem(
        path: AppRoutePath.settingsOrgProfile,
        label: 'Parametres',
        icon: Icons.settings_outlined),
    _NavigationItem(
        path: AppRoutePath.aiAssistant,
        label: 'Assistant IA',
        icon: Icons.smart_toy_outlined,
        moduleCode: 'ia_assist'),
    _NavigationItem(
        path: AppRoutePath.pricing,
        label: 'Tarifs',
        icon: Icons.price_change_outlined),
    _NavigationItem(
        path: AppRoutePath.about, label: 'A propos', icon: Icons.info_outline),
    // Added entries
    _NavigationItem(
        path: AppRoutePath.team, label: 'Équipe', icon: Icons.group_outlined),
    _NavigationItem(
        path: AppRoutePath.search,
        label: 'Recherche',
        icon: Icons.search_outlined),
    _NavigationItem(
        path: AppRoutePath.favorites,
        label: 'Favoris',
        icon: Icons.star_outline),
    _NavigationItem(
        path: AppRoutePath.trash,
        label: 'Corbeille',
        icon: Icons.delete_outline),
  ];
}

class _StatusBannerBar extends StatelessWidget {
  const _StatusBannerBar({required this.banner});

  final StatusBanner banner;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final background = switch (banner.level) {
      StatusLevel.warning => colorScheme.tertiaryContainer,
      StatusLevel.incident => colorScheme.errorContainer,
      StatusLevel.info => colorScheme.primaryContainer,
    };
    final foreground = switch (banner.level) {
      StatusLevel.warning => colorScheme.onTertiaryContainer,
      StatusLevel.incident => colorScheme.onErrorContainer,
      StatusLevel.info => colorScheme.onPrimaryContainer,
    };

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      color: background.withValues(alpha: 0.9),
      child: Row(
        children: [
          Icon(
            _iconForLevel(banner.level),
            color: foreground,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              banner.message,
              style: Theme.of(context)
                  .textTheme
                  .bodyMedium
                  ?.copyWith(color: foreground),
            ),
          ),
          if (banner.createdAt != null) ...[
            const SizedBox(width: 12),
            Text(
              _formatTimestamp(banner.createdAt!),
              style: Theme.of(context)
                  .textTheme
                  .labelSmall
                  ?.copyWith(color: foreground.withValues(alpha: 0.8)),
            ),
          ],
        ],
      ),
    );
  }

  IconData _iconForLevel(StatusLevel level) {
    return switch (level) {
      StatusLevel.warning => Icons.warning_amber_outlined,
      StatusLevel.incident => Icons.report_gmailerrorred_outlined,
      StatusLevel.info => Icons.info_outline,
    };
  }

  String _formatTimestamp(DateTime timestamp) {
    return '${timestamp.day.toString().padLeft(2, '0')}/${timestamp.month.toString().padLeft(2, '0')} '
        '${timestamp.hour.toString().padLeft(2, '0')}:${timestamp.minute.toString().padLeft(2, '0')}';
  }
}

Future<void> _showMoreMenu(
  BuildContext context,
  List<_NavigationItem> items,
  void Function(String path) onSelect,
) async {
  await showModalBottomSheet(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (ctx) {
      final theme = Theme.of(ctx);
      final color = theme.colorScheme;
      final media = MediaQuery.of(ctx);
      final maxHeight =
          media.size.height * 0.9; // keep up to 90% height visible
      return ConstrainedBox(
        constraints: BoxConstraints(maxHeight: maxHeight),
        child: Padding(
          padding:
              EdgeInsets.fromLTRB(16, 12, 16, 16 + media.viewInsets.bottom),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Plus', style: theme.textTheme.titleMedium),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: [
                    for (final it in items)
                      _MoreTile(
                        icon: it.icon,
                        label: it.label,
                        onTap: () {
                          Navigator.of(ctx).pop();
                          onSelect(it.path);
                        },
                        color: color,
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
      );
    },
  );
}

class _MoreTile extends StatelessWidget {
  const _MoreTile({
    required this.icon,
    required this.label,
    required this.onTap,
    required this.color,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final ColorScheme color;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        width: 160,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.outlineVariant),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: color.primary),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                label,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
