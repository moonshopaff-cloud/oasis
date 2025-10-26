import 'package:flutter/material.dart';

class FaqPage extends StatelessWidget {
  const FaqPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('FAQ'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(24.0),
        children: [
          Text(
            'Questions fréquemment posées',
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          const SizedBox(height: 24),
          _buildFaqItem(
            context,
            question: 'Comment créer ma première facture ?',
            answer:
                'Rendez-vous sur la page Factures, cliquez sur "Nouvelle facture", sélectionnez un client, ajoutez des produits ou services, puis validez. Vous pourrez ensuite générer un PDF et l\'envoyer par email.',
          ),
          _buildFaqItem(
            context,
            question: 'Comment importer mes clients existants ?',
            answer:
                'Allez sur la page Import/Export, cliquez sur "Importer des clients" et sélectionnez un fichier CSV contenant vos données. Le fichier doit contenir les colonnes : Nom, Email, Téléphone, Adresse, etc.',
          ),
          _buildFaqItem(
            context,
            question: 'Puis-je personnaliser mes factures ?',
            answer:
                'Oui ! Depuis les paramètres de votre organisation, vous pouvez ajouter votre logo, modifier les informations de l\'entreprise et personnaliser le format des factures.',
          ),
          _buildFaqItem(
            context,
            question: 'Comment suivre mes paiements ?',
            answer:
                'Chaque facture a un statut (brouillon, envoyée, payée, annulée). Vous pouvez marquer une facture comme payée depuis la page de détail de la facture.',
          ),
          _buildFaqItem(
            context,
            question: 'Quelle est la différence entre les plans Free, Pro et Enterprise ?',
            answer:
                'Le plan Free permet 100 factures/mois, 50 clients et 2 utilisateurs. Le plan Pro offre des factures et clients illimités, 10 utilisateurs et l\'accès à l\'API. Le plan Enterprise inclut toutes les fonctionnalités sans limitation.',
          ),
          _buildFaqItem(
            context,
            question: 'Comment inviter des membres de mon équipe ?',
            answer:
                'Allez dans Paramètres > Équipe, cliquez sur "Inviter un membre" et entrez l\'email de la personne. Elle recevra une invitation par email.',
          ),
          _buildFaqItem(
            context,
            question: 'Mes données sont-elles sécurisées ?',
            answer:
                'Oui ! Toutes les données sont chiffrées en transit (HTTPS) et au repos. Nous utilisons Supabase pour l\'hébergement des données avec des sauvegardes quotidiennes.',
          ),
          _buildFaqItem(
            context,
            question: 'Puis-je exporter toutes mes données ?',
            answer:
                'Oui, vous pouvez exporter vos clients et produits au format CSV depuis la page Import/Export. Les factures peuvent être exportées individuellement en PDF.',
          ),
          _buildFaqItem(
            context,
            question: 'Comment annuler mon abonnement ?',
            answer:
                'Rendez-vous dans Paramètres > Abonnement et cliquez sur "Annuler l\'abonnement". Vos données seront conservées et vous pourrez réactiver votre compte à tout moment.',
          ),
          const SizedBox(height: 24),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Vous ne trouvez pas votre réponse ?',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Contactez notre équipe de support qui se fera un plaisir de vous aider.',
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton.icon(
                    onPressed: () {
                      // Open support contact
                    },
                    icon: const Icon(Icons.support_agent),
                    label: const Text('Contacter le support'),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFaqItem(
    BuildContext context, {
    required String question,
    required String answer,
  }) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ExpansionTile(
        title: Text(
          question,
          style: const TextStyle(fontWeight: FontWeight.w500),
        ),
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Text(answer),
          ),
        ],
      ),
    );
  }
}
