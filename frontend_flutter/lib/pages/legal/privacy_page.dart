import 'package:flutter/material.dart';

class PrivacyPage extends StatelessWidget {
  const PrivacyPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Politique de confidentialite')),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Text(
            'Synthese de notre politique (voir docs/RGPD_POLICY.md pour la version complete).',
            style: Theme.of(context).textTheme.bodyLarge,
          ),
          const SizedBox(height: 16),
          const _Section(
            title: 'Collecte des donnees',
            points: [
              'Identite, coordonnees professionnelles et donnees de facturation are collecteés pour gerer l\'organisation.',
              'Les journaux d\'activite sont conserves pour la securite et l\'audit.',
            ],
          ),
          const _Section(
            title: 'Base legale',
            points: [
              'Execution du contrat pour la fourniture des services Oasis.',
              'Consentement explicite pour les communications marketing et les automatisations IA.',
            ],
          ),
          const _Section(
            title: 'Droits des utilisateurs',
            points: [
              'Acces, rectification, portabilite et suppression via le module RGPD.',
              'Retrait du consentement a tout moment depuis la page Consentement.',
            ],
          ),
          const _Section(
            title: 'Conservation',
            points: [
              'Les donnees sont conservees durant la relation contractuelle puis 30 jours avant suppression.',
              'Les sauvegardes chiffrees sont gerees selon docs/SECURITY.md.',
            ],
          ),
          const _Section(
            title: 'Sous-traitants',
            points: [
              'Supabase (hebergement des donnees), provider email transactionnel, et stockage objet.',
              'La liste detaillee est disponible sur demande via support@oasis.dev.',
            ],
          ),
        ],
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.points});

  final String title;
  final List<String> points;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 10),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: Theme.of(context)
                  .textTheme
                  .titleMedium
                  ?.copyWith(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            for (final point in points)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('• '),
                    Expanded(child: Text(point)),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
