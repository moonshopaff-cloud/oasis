import 'package:flutter/material.dart';

class ChangelogPage extends StatelessWidget {
  const ChangelogPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Notes de version'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(24.0),
        children: [
          Text(
            'Historique des versions',
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          const SizedBox(height: 24),
          _buildVersionCard(
            context,
            version: '0.5.0',
            date: '26 Octobre 2025',
            changes: [
              'Ajout de l\'assistant d\'onboarding en 4 étapes',
              'Import/Export CSV pour clients et produits',
              'Nouveaux widgets de chargement (skeletons)',
              'États vides améliorés avec actions rapides',
              'Pages d\'aide, FAQ et notes de version',
              'Améliorations d\'accessibilité et SEO',
            ],
          ),
          _buildVersionCard(
            context,
            version: '0.4.0',
            date: '20 Octobre 2025',
            changes: [
              'Infrastructure de facturation avec Stripe',
              'Gestion des plans (Free, Pro, Enterprise)',
              'Webhooks pour les événements Stripe',
              'Génération de PDF pour les factures',
              'Workflows de déploiement CI/CD',
              'En-têtes de sécurité CSP',
            ],
          ),
          _buildVersionCard(
            context,
            version: '0.3.0',
            date: '15 Octobre 2025',
            changes: [
              'Module de conformité RGPD',
              'Audit trail pour toutes les opérations',
              'Gestion des consentements utilisateurs',
              'Export des données personnelles',
              'Suppression des données (droit à l\'oubli)',
              'Logs d\'audit sécurisés',
            ],
          ),
          _buildVersionCard(
            context,
            version: '0.2.0',
            date: '10 Octobre 2025',
            changes: [
              'Module de reporting avancé',
              'Graphiques de performance',
              'Exports de rapports en PDF',
              'Tableaux de bord personnalisables',
              'Analyse des ventes et revenus',
            ],
          ),
          _buildVersionCard(
            context,
            version: '0.1.0',
            date: '1 Octobre 2025',
            changes: [
              'Version initiale d\'Oasis',
              'Gestion des clients',
              'Gestion des produits',
              'Facturation de base',
              'Tableau de bord',
              'Authentification avec Supabase',
              'Multi-tenant (organisations)',
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildVersionCard(
    BuildContext context, {
    required String version,
    required String date,
    required List<String> changes,
  }) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: Theme.of(context).primaryColor,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    'v$version',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  date,
                  style: TextStyle(
                    color: Colors.grey[600],
                    fontSize: 14,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            ...changes.map(
              (change) => Padding(
                padding: const EdgeInsets.only(bottom: 8.0),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.check_circle,
                      size: 18,
                      color: Colors.green,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(change),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
