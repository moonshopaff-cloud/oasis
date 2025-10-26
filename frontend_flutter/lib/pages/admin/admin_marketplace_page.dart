import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

/// Page: Marketplace des modules
/// Route: /admin/marketplace
/// Gestion des ~35 modules micro-services
class AdminMarketplacePage extends ConsumerStatefulWidget {
  const AdminMarketplacePage({super.key});

  @override
  ConsumerState<AdminMarketplacePage> createState() =>
      _AdminMarketplacePageState();
}

class _AdminMarketplacePageState extends ConsumerState<AdminMarketplacePage> {
  String _selectedCategory = 'all';
  String _searchQuery = '';

  final List<Map<String, dynamic>> _modules = [
    // Finance
    {
      'slug': 'billing_advanced',
      'name': 'Facturation Avancée',
      'category': 'finance',
      'price': 10,
      'active': true
    },
    {
      'slug': 'accounting_full',
      'name': 'Comptabilité Complète',
      'category': 'finance',
      'price': 10,
      'active': true
    },
    {
      'slug': 'subscriptions_mgmt',
      'name': 'Gestion Abonnements',
      'category': 'finance',
      'price': 10,
      'active': true
    },

    // Commerce
    {
      'slug': 'ecommerce_basic',
      'name': 'E-commerce Basic',
      'category': 'commerce',
      'price': 10,
      'active': true
    },
    {
      'slug': 'pos_retail',
      'name': 'Caisse Enregistreuse',
      'category': 'commerce',
      'price': 10,
      'active': true
    },
    {
      'slug': 'rentals_mgmt',
      'name': 'Gestion Location',
      'category': 'commerce',
      'price': 10,
      'active': true
    },

    // RH
    {
      'slug': 'rh_planning',
      'name': 'Planning RH',
      'category': 'rh',
      'price': 10,
      'active': true
    },
    {
      'slug': 'rh_payroll',
      'name': 'Paie & Salaires',
      'category': 'rh',
      'price': 10,
      'active': true
    },

    // Logistique
    {
      'slug': 'logistics_delivery',
      'name': 'Gestion Livraisons',
      'category': 'logistics',
      'price': 10,
      'active': true
    },
    {
      'slug': 'warehouse_mgmt',
      'name': 'Gestion Entrepôt',
      'category': 'logistics',
      'price': 10,
      'active': true
    },

    // Marketing
    {
      'slug': 'email_marketing',
      'name': 'Email Marketing',
      'category': 'marketing',
      'price': 10,
      'active': true
    },
    {
      'slug': 'loyalty_program',
      'name': 'Programme Fidélité',
      'category': 'marketing',
      'price': 10,
      'active': true
    },

    // Autres
    {
      'slug': 'gdpr_compliance',
      'name': 'Conformité RGPD',
      'category': 'legal',
      'price': 10,
      'active': true
    },
    {
      'slug': 'security_advanced',
      'name': 'Sécurité Avancée',
      'category': 'tech',
      'price': 10,
      'active': true
    },
  ];

  List<Map<String, dynamic>> get _filteredModules {
    return _modules.where((module) {
      final matchesCategory =
          _selectedCategory == 'all' || module['category'] == _selectedCategory;
      final matchesSearch = module['name']
              .toString()
              .toLowerCase()
              .contains(_searchQuery.toLowerCase()) ||
          module['slug']
              .toString()
              .toLowerCase()
              .contains(_searchQuery.toLowerCase());
      return matchesCategory && matchesSearch;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Marketplace des Modules'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () {
              // Ajouter un nouveau module
            },
            tooltip: 'Nouveau module',
          ),
        ],
      ),
      body: Column(
        children: [
          // Filtres et recherche
          Container(
            padding: const EdgeInsets.all(16),
            color: Theme.of(context).colorScheme.surface,
            child: Column(
              children: [
                // Barre de recherche
                TextField(
                  decoration: InputDecoration(
                    hintText: 'Rechercher un module...',
                    prefixIcon: const Icon(Icons.search),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    filled: true,
                    fillColor: Colors.white,
                  ),
                  onChanged: (value) {
                    setState(() {
                      _searchQuery = value;
                    });
                  },
                ),
                const SizedBox(height: 16),

                // Filtres par catégorie
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _CategoryChip(
                        label: 'Tous',
                        isSelected: _selectedCategory == 'all',
                        onSelected: () =>
                            setState(() => _selectedCategory = 'all'),
                      ),
                      _CategoryChip(
                        label: 'Finance',
                        isSelected: _selectedCategory == 'finance',
                        onSelected: () =>
                            setState(() => _selectedCategory = 'finance'),
                      ),
                      _CategoryChip(
                        label: 'Commerce',
                        isSelected: _selectedCategory == 'commerce',
                        onSelected: () =>
                            setState(() => _selectedCategory = 'commerce'),
                      ),
                      _CategoryChip(
                        label: 'RH',
                        isSelected: _selectedCategory == 'rh',
                        onSelected: () =>
                            setState(() => _selectedCategory = 'rh'),
                      ),
                      _CategoryChip(
                        label: 'Logistique',
                        isSelected: _selectedCategory == 'logistics',
                        onSelected: () =>
                            setState(() => _selectedCategory = 'logistics'),
                      ),
                      _CategoryChip(
                        label: 'Marketing',
                        isSelected: _selectedCategory == 'marketing',
                        onSelected: () =>
                            setState(() => _selectedCategory = 'marketing'),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Statistiques
          Container(
            padding: const EdgeInsets.all(16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _StatItem(
                  label: 'Total modules',
                  value: _modules.length.toString(),
                  icon: Icons.extension,
                ),
                _StatItem(
                  label: 'Modules actifs',
                  value: _modules
                      .where((m) => m['active'] == true)
                      .length
                      .toString(),
                  icon: Icons.check_circle,
                ),
                _StatItem(
                  label: 'Prix unitaire',
                  value: '10€',
                  icon: Icons.euro,
                ),
              ],
            ),
          ),

          // Liste des modules
          Expanded(
            child: GridView.builder(
              padding: const EdgeInsets.all(16),
              gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                maxCrossAxisExtent: 320,
                childAspectRatio: 1.2,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
              ),
              itemCount: _filteredModules.length,
              itemBuilder: (context, index) {
                final module = _filteredModules[index];
                return _ModuleCard(
                  name: module['name'],
                  slug: module['slug'],
                  category: module['category'],
                  price: module['price'],
                  isActive: module['active'],
                  onToggle: () {
                    setState(() {
                      module['active'] = !module['active'];
                    });
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _CategoryChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onSelected;

  const _CategoryChip({
    required this.label,
    required this.isSelected,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: FilterChip(
        label: Text(label),
        selected: isSelected,
        onSelected: (_) => onSelected(),
        selectedColor: Theme.of(context).primaryColor.withOpacity(0.2),
      ),
    );
  }
}

class _StatItem extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;

  const _StatItem({
    required this.label,
    required this.value,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icon, size: 32, color: Theme.of(context).primaryColor),
        const SizedBox(height: 8),
        Text(
          value,
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Colors.grey[600],
              ),
        ),
      ],
    );
  }
}

class _ModuleCard extends StatelessWidget {
  final String name;
  final String slug;
  final String category;
  final int price;
  final bool isActive;
  final VoidCallback onToggle;

  const _ModuleCard({
    required this.name,
    required this.slug,
    required this.category,
    required this.price,
    required this.isActive,
    required this.onToggle,
  });

  IconData _getCategoryIcon() {
    switch (category) {
      case 'finance':
        return Icons.account_balance;
      case 'commerce':
        return Icons.shopping_cart;
      case 'rh':
        return Icons.people;
      case 'logistics':
        return Icons.local_shipping;
      case 'marketing':
        return Icons.campaign;
      case 'legal':
        return Icons.gavel;
      case 'tech':
        return Icons.security;
      default:
        return Icons.extension;
    }
  }

  Color _getCategoryColor() {
    switch (category) {
      case 'finance':
        return Colors.green;
      case 'commerce':
        return Colors.blue;
      case 'rh':
        return Colors.orange;
      case 'logistics':
        return Colors.purple;
      case 'marketing':
        return Colors.pink;
      case 'legal':
        return Colors.red;
      case 'tech':
        return Colors.indigo;
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: _getCategoryColor().withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    _getCategoryIcon(),
                    color: _getCategoryColor(),
                    size: 24,
                  ),
                ),
                const Spacer(),
                Switch(
                  value: isActive,
                  onChanged: (_) => onToggle(),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              name,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 4),
            Text(
              slug,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Colors.grey[600],
                    fontFamily: 'monospace',
                  ),
            ),
            const Spacer(),
            Row(
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: _getCategoryColor().withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    category.toUpperCase(),
                    style: TextStyle(
                      color: _getCategoryColor(),
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const Spacer(),
                Text(
                  '$price€/mois',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: Theme.of(context).primaryColor,
                      ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
