import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:oasis/router/app_routes.dart';

/// Dashboard du module Menu - Vue d'ensemble des menus
class MenuDashboardPage extends HookConsumerWidget {
  const MenuDashboardPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Gestion des menus'),
        actions: [
          FilledButton.icon(
            onPressed: () => context.push(AppRoutePath.menuCategories),
            icon: const Icon(Icons.add),
            label: const Text('Nouvelle catégorie'),
          ),
          const SizedBox(width: 16),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          // Statistiques rapides
          Row(
            children: [
              Expanded(
                child: _StatCard(
                  title: 'Plats actifs',
                  value: '45',
                  icon: Icons.restaurant_menu,
                  color: Colors.blue,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _StatCard(
                  title: 'Catégories',
                  value: '8',
                  icon: Icons.category,
                  color: Colors.green,
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),

          // Actions rapides
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Actions rapides',
                      style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 16),
                  Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    children: [
                      OutlinedButton.icon(
                        onPressed: () => context.push(AppRoutePath.menuItems),
                        icon: const Icon(Icons.restaurant_menu),
                        label: const Text('Gérer les plats'),
                      ),
                      OutlinedButton.icon(
                        onPressed: () =>
                            context.push(AppRoutePath.menuCategories),
                        icon: const Icon(Icons.category),
                        label: const Text('Catégories'),
                      ),
                      OutlinedButton.icon(
                        onPressed: () => context.push(AppRoutePath.menuPricing),
                        icon: const Icon(Icons.euro),
                        label: const Text('Tarification'),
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

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
  });

  final String title;
  final String value;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Card(
      color: color.withValues(alpha: 0.1),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Icon(icon, size: 40, color: color),
            const SizedBox(height: 12),
            Text(value,
                style: Theme.of(context)
                    .textTheme
                    .headlineMedium
                    ?.copyWith(color: color, fontWeight: FontWeight.bold)),
            Text(title, style: Theme.of(context).textTheme.bodyMedium),
          ],
        ),
      ),
    );
  }
}
