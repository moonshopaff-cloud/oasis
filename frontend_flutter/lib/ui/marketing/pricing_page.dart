import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:oasis/i18n/simple_i18n.dart';
import 'package:oasis/router/app_routes.dart';

class PricingPage extends StatelessWidget {
  const PricingPage({super.key});

  @override
  Widget build(BuildContext context) {
    final plans = _pricingPlans(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(context.t('pricing.title', 'Tarifs Oasis Universe')),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Text(
                context.t(
                  'pricing.subtitle',
                  'Payez uniquement ce dont votre equipe a besoin.',
                ),
                style: Theme.of(context)
                    .textTheme
                    .headlineMedium
                    ?.copyWith(fontWeight: FontWeight.bold),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              Text(
                context.t(
                  'pricing.tagline',
                  'Modele pay-as-you-grow, modules, skills IA et packs verticaux.',
                ),
                style: Theme.of(context)
                    .textTheme
                    .bodyLarge
                    ?.copyWith(color: Colors.grey[700]),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 36),
              LayoutBuilder(
                builder: (context, constraints) {
                  final isWide = constraints.maxWidth > 1000;
                  final widgets = plans
                      .map(
                        (plan) => Expanded(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            child: _PlanCard(plan: plan),
                          ),
                        ),
                      )
                      .toList();
                  if (isWide) {
                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: widgets,
                    );
                  }
                  return Column(
                    children: widgets
                        .map(
                          (entry) => Padding(
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            child: entry,
                          ),
                        )
                        .toList(),
                  );
                },
              ),
              const SizedBox(height: 48),
              const _PricingFaq(),
            ],
          ),
        ),
      ),
    );
  }

  List<_Plan> _pricingPlans(BuildContext context) {
    return [
      _Plan(
        name: context.t('pricing.starter', 'Starter'),
        price: context.t('pricing.starter.price', 'Gratuit'),
        description: context.t(
          'pricing.starter.desc',
          'Ideal pour demarrer avec les fonctions essentielles.',
        ),
        highlights: [
          context.t('pricing.starter.h1', 'Authentification, portail client'),
          context.t('pricing.starter.h2', 'CRM simple et produits de base'),
          context.t('pricing.starter.h3', 'Factures et devis basiques'),
          context.t('pricing.starter.h4', '100 actions IA en mode brouillon'),
        ],
        ctaLabel: context.t('pricing.starter.cta', 'Commencer'),
        onTap: (ctx) => ctx.go(AppRoutePath.register),
      ),
      _Plan(
        name: context.t('pricing.core', 'Core a la carte'),
        price: context.t('pricing.core.price', 'Modules 14,50 - 29 EUR'),
        description: context.t(
          'pricing.core.desc',
          'Composez votre back-office avec les modules metiers necessaires.',
        ),
        highlights: [
          context.t('pricing.core.h1', 'Activation a la carte des modules'),
          context.t('pricing.core.h2', 'Workflow, marketing, finance, RH'),
          context.t('pricing.core.h3', 'Marketplace avec filtres metiers'),
          context.t('pricing.core.h4', 'Extensible sans migration'),
        ],
        ctaLabel: context.t('pricing.core.cta', 'Ouvrir le Marketplace'),
        onTap: (ctx) => ctx.go(AppRoutePath.marketplace2026),
      ),
      _Plan(
        name: context.t('pricing.skills', 'Skills IA'),
        price: context.t('pricing.skills.price', '4,99 - 9,99 EUR'),
        description: context.t(
          'pricing.skills.desc',
          'Ajoutez des briques IA specifiques, pretes mais desactivees par defaut.',
        ),
        highlights: [
          context.t('pricing.skills.h1', 'RAG generique et resumes automatiques'),
          context.t('pricing.skills.h2', 'Logs, quotas et supervision inclus'),
          context.t('pricing.skills.h3', 'Compatible avec IA Proxy v2026.1'),
          context.t('pricing.skills.h4', 'Activation reversible sans impact'),
        ],
        ctaLabel: context.t('pricing.skills.cta', 'Explorer les skills'),
        onTap: (ctx) => ctx.go(AppRoutePath.marketplace2026),
      ),
      _Plan(
        name: context.t('pricing.pro', 'Oasis Pro'),
        price: context.t('pricing.pro.price', '69 EUR / mois'),
        accentColor: Colors.amber[600],
        description: context.t(
          'pricing.pro.desc',
          'Plateforme complete avec gouvernance, support prioritaire et quotas IA etendus.',
        ),
        highlights: [
          context.t('pricing.pro.h1', '10 modules + 10 skills IA inclus'),
          context.t('pricing.pro.h2', '5 000 actions IA par mois'),
          context.t('pricing.pro.h3', 'Support prioritaire et formation'),
          context.t('pricing.pro.h4', 'APIs avancees et analytics dediees'),
        ],
        ctaLabel: context.t('pricing.pro.cta', 'Contacter le support'),
        onTap: (ctx) => ScaffoldMessenger.of(ctx).showSnackBar(
          SnackBar(
            content: Text(
              context.t(
                'pricing.pro.cta_message',
                'Contactez-nous via support@oasis-universe.com.',
              ),
            ),
          ),
        ),
      ),
    ];
  }
}

class _PlanCard extends StatelessWidget {
  const _PlanCard({required this.plan});

  final _Plan plan;

  @override
  Widget build(BuildContext context) {
    final backgroundColor = plan.accentColor == null
        ? null
        : plan.accentColor!.withValues(alpha: 0.1);

    return Card(
      elevation: plan.accentColor != null ? 6 : 2,
      color: backgroundColor,
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (plan.accentColor != null)
              Chip(
                backgroundColor: plan.accentColor,
                label: Text(
                  context.t('pricing.best_choice', 'Recommande'),
                  style: const TextStyle(color: Colors.black),
                ),
              ),
            if (plan.accentColor != null) const SizedBox(height: 16),
            Text(
              plan.name,
              style: Theme.of(context)
                  .textTheme
                  .headlineSmall
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Text(
              plan.price,
              style: Theme.of(context)
                  .textTheme
                  .titleLarge
                  ?.copyWith(color: plan.accentColor ?? Colors.blueGrey),
            ),
            const SizedBox(height: 12),
            Text(
              plan.description,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 16),
            for (final item in plan.highlights)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.check, color: Colors.green, size: 20),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        item,
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => plan.onTap(context),
                style: plan.accentColor != null
                    ? ElevatedButton.styleFrom(
                        backgroundColor: plan.accentColor,
                        foregroundColor: Colors.black,
                      )
                    : null,
                child: Text(plan.ctaLabel),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PricingFaq extends StatelessWidget {
  const _PricingFaq();

  @override
  Widget build(BuildContext context) {
    final entries = [
      (
        context.t(
          'pricing.faq.q1',
          'Puis-je ajuster mon plan sans coupure ?',
        ),
        context.t(
          'pricing.faq.a1',
          'Oui, les changements sont effectifs immediatement et les modules restent actifs.',
        ),
      ),
      (
        context.t(
          'pricing.faq.q2',
          'Comment fonctionne la facturation des modules a la carte ?',
        ),
        context.t(
          'pricing.faq.a2',
          'Chaque module active est facture mensuellement. Vous pouvez desactiver a tout moment.',
        ),
      ),
      (
        context.t(
          'pricing.faq.q3',
          'Que se passe-t-il si je depasse mon quota IA ?',
        ),
        context.t(
          'pricing.faq.a3',
          'Vous recevez une alerte. Les appels IA sont bloques par lIA Proxy tant que le quota nest pas etendu.',
        ),
      ),
    ];

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              context.t('pricing.faq.title', 'Questions frequentes'),
              style: Theme.of(context)
                  .textTheme
                  .titleLarge
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            for (final entry in entries)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      entry.$1,
                      style: Theme.of(context)
                          .textTheme
                          .titleMedium
                          ?.copyWith(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      entry.$2,
                      style: Theme.of(context)
                          .textTheme
                          .bodyMedium
                          ?.copyWith(color: Colors.grey[700]),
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

class _Plan {
  _Plan({
    required this.name,
    required this.price,
    required this.description,
    required this.highlights,
    required this.ctaLabel,
    required this.onTap,
    this.accentColor,
  });

  final String name;
  final String price;
  final String description;
  final List<String> highlights;
  final String ctaLabel;
  final void Function(BuildContext) onTap;
  final Color? accentColor;
}

