import 'package:flutter/material.dart';

class HelpPage extends StatelessWidget {
  const HelpPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Aide'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(24.0),
        children: [
          Text(
            'Centre d\'aide Oasis',
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          const SizedBox(height: 24),
          _buildSection(
            context,
            title: 'Démarrage rapide',
            icon: Icons.rocket_launch,
            content:
                'Bienvenue sur Oasis ! Pour commencer, complétez l\'assistant d\'onboarding qui vous guidera à travers la configuration initiale de votre compte.',
          ),
          _buildSection(
            context,
            title: 'Gestion des clients',
            icon: Icons.people,
            content:
                'Ajoutez et gérez vos clients depuis la page Clients. Vous pouvez importer des clients en masse via un fichier CSV depuis la page Import/Export.',
          ),
          _buildSection(
            context,
            title: 'Gestion des produits',
            icon: Icons.inventory_2,
            content:
                'Créez votre catalogue de produits et services. Définissez les prix, le stock et les catégories pour chaque produit.',
          ),
          _buildSection(
            context,
            title: 'Facturation',
            icon: Icons.receipt_long,
            content:
                'Créez des factures pour vos clients, suivez les paiements et générez des PDF. Les factures peuvent être envoyées par email directement depuis la plateforme.',
          ),
          _buildSection(
            context,
            title: 'Tableau de bord',
            icon: Icons.dashboard,
            content:
                'Consultez vos indicateurs clés : chiffre d\'affaires, factures en attente, clients actifs et graphiques de performance.',
          ),
          _buildSection(
            context,
            title: 'Import / Export',
            icon: Icons.import_export,
            content:
                'Importez et exportez vos données au format CSV pour faciliter les migrations et sauvegardes.',
          ),
          const SizedBox(height: 24),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.support_agent, color: Theme.of(context).primaryColor),
                      const SizedBox(width: 8),
                      Text(
                        'Besoin d\'aide ?',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Si vous avez des questions, consultez notre FAQ ou contactez notre équipe de support.',
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      ElevatedButton.icon(
                        onPressed: () {
                          Navigator.pushNamed(context, '/faq');
                        },
                        icon: const Icon(Icons.question_answer),
                        label: const Text('FAQ'),
                      ),
                      const SizedBox(width: 8),
                      OutlinedButton.icon(
                        onPressed: () {
                          // Open support email or chat
                        },
                        icon: const Icon(Icons.email),
                        label: const Text('Contacter le support'),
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

  Widget _buildSection(
    BuildContext context, {
    required String title,
    required IconData icon,
    required String content,
  }) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: ExpansionTile(
        leading: Icon(icon),
        title: Text(title),
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Text(content),
          ),
        ],
      ),
    );
  }
}
