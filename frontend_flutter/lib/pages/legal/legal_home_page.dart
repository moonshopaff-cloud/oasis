import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:oasis/router/app_routes.dart';

class LegalHomePage extends StatelessWidget {
  const LegalHomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Centre de conformite'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Text(
            'Consultez nos engagements juridiques et securite avant de poursuivre.',
            style: Theme.of(context).textTheme.bodyLarge,
          ),
          const SizedBox(height: 16),
          _LegalCard(
            icon: Icons.article_outlined,
            title: 'Conditions d\'utilisation',
            description:
                'Cadre contractuel, obligations mutuelles et procedure de resilition.',
            onTap: () => context.push(AppRoutePath.legalTerms),
            color: colorScheme.primaryContainer,
            iconColor: colorScheme.onPrimaryContainer,
          ),
          _LegalCard(
            icon: Icons.privacy_tip_outlined,
            title: 'Politique de confidentialite',
            description:
                'Traitement des donnees personnelles, droits RGPD et securite.',
            onTap: () => context.push(AppRoutePath.legalPrivacy),
            color: colorScheme.secondaryContainer,
            iconColor: colorScheme.onSecondaryContainer,
          ),
          _LegalCard(
            icon: Icons.shield_outlined,
            title: 'Mesures de securite',
            description:
                'Synthese des controles techniques de docs/SECURITY.md (chiffrement, sauvegardes).',
            onTap: () => showDialog<void>(
              context: context,
              builder: (context) => const _SecurityDialog(),
            ),
            color: colorScheme.tertiaryContainer,
            iconColor: colorScheme.onTertiaryContainer,
          ),
        ],
      ),
    );
  }
}

class _LegalCard extends StatelessWidget {
  const _LegalCard({
    required this.icon,
    required this.title,
    required this.description,
    required this.onTap,
    required this.color,
    required this.iconColor,
  });

  final IconData icon;
  final String title;
  final String description;
  final VoidCallback onTap;
  final Color color;
  final Color iconColor;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Row(
            children: [
              Container(
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(12),
                ),
                padding: const EdgeInsets.all(12),
                child: Icon(icon, color: iconColor, size: 28),
              ),
              const SizedBox(width: 20),
              Expanded(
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
                    const SizedBox(height: 6),
                    Text(
                      description,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Ouvrir',
                      style: Theme.of(context).textTheme.labelLarge?.copyWith(
                          color: Theme.of(context).colorScheme.primary),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SecurityDialog extends StatelessWidget {
  const _SecurityDialog();

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Mesures de securite'),
      content: const SingleChildScrollView(
        child: Text(
          '- Chiffrement au repos (AES-256) et en transit (TLS 1.2+).\n'
          '- Journalisation des acces et audit traceable via la console Admin.\n'
          '- Sauvegardes automatiques quotidiennes, retention 30 jours.\n'
          '- Gestion des incidents detaillee dans docs/SECURITY.md.',
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Fermer'),
        ),
      ],
    );
  }
}
