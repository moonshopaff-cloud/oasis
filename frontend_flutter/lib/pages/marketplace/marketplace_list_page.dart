import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:oasis/providers/modules_provider.dart';
import 'package:oasis/router/app_routes.dart';

class MarketplaceListPage extends HookConsumerWidget {
  const MarketplaceListPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final modulesAsync = ref.watch(modulesProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Marketplace')),
      body: modulesAsync.when(
        data: (modules) {
          if (modules.isEmpty) {
            return const Center(
                child: Text('Aucun module disponible pour le moment.'));
          }
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: modules.length,
            itemBuilder: (context, index) {
              final module = modules[index];
              return Card(
                child: ListTile(
                  leading: Icon(
                    module.active
                        ? Icons.check_circle
                        : Icons.add_circle_outline,
                    color: module.active ? Colors.green : null,
                  ),
                  title: Text(module.name),
                  subtitle: Text(
                    module.description.isEmpty
                        ? 'Module ${module.kind}'
                        : module.description,
                  ),
                  trailing: Text(
                    module.pricePerMonth == 0
                        ? 'Inclus'
                        : '${module.pricePerMonth.toStringAsFixed(0)} €/mois',
                  ),
                  onTap: () =>
                      context.go(AppRoutePath.marketplaceDetail, extra: module),
                ),
              );
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) =>
            Center(child: Text('Impossible de charger les modules: $error')),
      ),
    );
  }
}
