import 'package:flutter/material.dart';

class TermsPage extends StatelessWidget {
  const TermsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Conditions d\'utilisation')),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Text(
            'Version courte des CGU (voir docs/BILLING_RULES_FR.md pour le detail complet).',
            style: Theme.of(context).textTheme.bodyLarge,
          ),
          const SizedBox(height: 16),
          const _Section(
            title: '1. Objet',
            points: [
              'Oasis fournit une plateforme SaaS modulaire pour les entreprises.',
              'Chaque module est soumis a licences et limitations publiees dans la marketplace.',
            ],
          ),
          const _Section(
            title: '2. Compte et facturation',
            points: [
              'Le proprietaire du compte est responsable des informations et mises a jour de facturation.',
              'Les modules gratuits et payants sont factures selon les informations de docs/BILLING_RULES_FR.md.',
              'La resilition entraine la desactivation des modules et la retention des donnees pendant 30 jours.',
            ],
          ),
          const _Section(
            title: '3. Utilisation acceptable',
            points: [
              'Respect de la legislation en vigueur et interdiction des contenus illicites.',
              'Obligation de proteger les identifiants et d\'utiliser l\'authentification proposee.',
              'Signalement immediat des incidents de securite via le support Oasis.',
            ],
          ),
          const _Section(
            title: '4. Propriete intellectuelle',
            points: [
              'Les contenus charges sur Oasis restent la propriete du client.',
              'Les composants applicatifs et marques restent la propriete d\'Oasis.',
            ],
          ),
          const _Section(
            title: '5. Droit applicable',
            points: [
              'Les CGU sont gouvernees par le droit francais.',
              'Tout litige sera confie au tribunal de commerce de Paris sauf disposition contraire.',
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
