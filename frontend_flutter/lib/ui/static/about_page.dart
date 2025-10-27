import 'package:flutter/material.dart';
import 'package:oasis/i18n/simple_i18n.dart';
import 'package:url_launcher/url_launcher.dart';

class AboutPage extends StatelessWidget {
  const AboutPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(context.t('about.title', 'A propos d\'Oasis Universe')),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Column(
                  children: [
                    Icon(Icons.eco, size: 72, color: Theme.of(context).primaryColor),
                    const SizedBox(height: 16),
                    Text(
                      context.t('about.headline', 'Oasis Universe IA'),
                      style: Theme.of(context)
                          .textTheme
                          .displaySmall
                          ?.copyWith(fontWeight: FontWeight.bold),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      context.t(
                        'about.tagline',
                        'Plateforme SaaS modulaire, responsable et designee pour la croissance.',
                      ),
                      style: Theme.of(context)
                          .textTheme
                          .titleMedium
                          ?.copyWith(color: Colors.grey[700]),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 40),
              _SectionTitle(
                icon: Icons.visibility_outlined,
                title: context.t('about.vision', 'Notre vision'),
              ),
              const SizedBox(height: 12),
              Text(
                context.t(
                  'about.vision.body1',
                  'Democratiser les outils de gestion professionnels en combinant modularite, IA et securite.',
                ),
                style: Theme.of(context).textTheme.bodyLarge,
              ),
              const SizedBox(height: 8),
              Text(
                context.t(
                  'about.vision.body2',
                  'Chaque organisation choisit ses modules, active ses skills IA et controle ses donnees sans dette technique.',
                ),
                style: Theme.of(context).textTheme.bodyLarge,
              ),
              const SizedBox(height: 32),
              Center(
                child: ElevatedButton.icon(
                  icon: const Icon(Icons.download_outlined),
                  label: Text(
                    context.t('about.download_mobile', 'Download the mobile app'),
                  ),
                  onPressed: () async {
                    final uri = Uri.parse(
                        'https://github.com/oasis-universe/oasis/releases');
                    if (await canLaunchUrl(uri)) {
                      await launchUrl(uri, mode: LaunchMode.externalApplication);
                    }
                  },
                ),
              ),
              const SizedBox(height: 16),
              _SectionTitle(
                icon: Icons.star_outline,
                title: context.t('about.values', 'Nos valeurs'),
              ),
              const SizedBox(height: 12),
              _ValueCard(
                icon: Icons.lock_outline,
                title: context.t('about.values.security', 'Securite et confiance'),
                description: context.t(
                  'about.values.security.desc',
                  'Chiffrement de bout en bout, RLS Supabase, supervision continue.',
                ),
              ),
              const SizedBox(height: 12),
              _ValueCard(
                icon: Icons.psychology_outlined,
                title: context.t('about.values.ia', 'IA responsable'),
                description: context.t(
                  'about.values.ia.desc',
                  'Infra IA activee par paliers, feature flags et audits pour rester maitre de vos decisions.',
                ),
              ),
              const SizedBox(height: 12),
              _ValueCard(
                icon: Icons.trending_up_outlined,
                title: context.t('about.values.scale', 'Croissance controlee'),
                description: context.t(
                  'about.values.scale.desc',
                  'Architectures modulaires, quotas IA et logs pour piloter votre scalabilite.',
                ),
              ),
              const SizedBox(height: 32),
              _SectionTitle(
                icon: Icons.balance,
                title: context.t('about.rgpd', 'Conformite RGPD'),
              ),
              const SizedBox(height: 12),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        context.t(
                          'about.rgpd.subtitle',
                          'Vos donnees, votre controle.',
                        ),
                        style: Theme.of(context)
                            .textTheme
                            .titleMedium
                            ?.copyWith(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        context.t(
                          'about.rgpd.body',
                          'Export et suppression disponibles depuis la page Mon Compte. Les traitements IA sont journalises dans ai_calls_log.',
                        ),
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        context.t(
                          'about.rgpd.commit',
                          'DPO: privacy@oasis-universe.com - registre des traitements mis a jour annuellement.',
                        ),
                        style: Theme.of(context)
                            .textTheme
                            .bodySmall
                            ?.copyWith(color: Colors.grey[600]),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 32),
              _SectionTitle(
                icon: Icons.support_agent_outlined,
                title: context.t('about.support', 'Support'),
              ),
              const SizedBox(height: 12),
              _SupportTile(
                icon: Icons.email_outlined,
                title: context.t('about.support.email', 'Email'),
                subtitle: 'support@oasis-universe.com',
              ),
              _SupportTile(
                icon: Icons.chat_bubble_outline,
                title: context.t('about.support.chat', 'Chat en direct'),
                subtitle: context.t(
                  'about.support.chat.hours',
                  'Du lundi au vendredi, 9h - 18h (CET)',
                ),
              ),
              _SupportTile(
                icon: Icons.menu_book_outlined,
                title: context.t('about.support.docs', 'Documentation'),
                subtitle: context.t(
                  'about.support.docs.desc',
                  'Guides, API et feuilles de route publiques.',
                ),
              ),
              const SizedBox(height: 32),
              Center(
                child: Column(
                  children: [
                    Text(
                      context.t(
                        'about.footer.version',
                        'Oasis Universe IA v2026.1 - Core (IA desactivee par defaut).',
                      ),
                      style: Theme.of(context)
                          .textTheme
                          .bodySmall
                          ?.copyWith(color: Colors.grey[600]),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      context.t(
                        'about.footer.copyright',
                        '© 2026 Oasis Universe. Tous droits reserves.',
                      ),
                      style: Theme.of(context)
                          .textTheme
                          .bodySmall
                          ?.copyWith(color: Colors.grey[600]),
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

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.icon, required this.title});

  final IconData icon;
  final String title;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, color: Theme.of(context).primaryColor),
        const SizedBox(width: 12),
        Text(
          title,
          style: Theme.of(context)
              .textTheme
              .headlineSmall
              ?.copyWith(fontWeight: FontWeight.bold),
        ),
      ],
    );
  }
}

class _ValueCard extends StatelessWidget {
  const _ValueCard({
    required this.icon,
    required this.title,
    required this.description,
  });

  final IconData icon;
  final String title;
  final String description;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: 32, color: Theme.of(context).primaryColor),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: Theme.of(context)
                        .textTheme
                        .titleMedium
                        ?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    description,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SupportTile extends StatelessWidget {
  const _SupportTile({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon),
      title: Text(title),
      subtitle: Text(subtitle),
      trailing: const Icon(Icons.arrow_forward_ios, size: 16),
      onTap: () {},
    );
  }
}

