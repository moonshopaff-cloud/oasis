import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:oasis/app_config.dart';
import 'package:oasis/providers/auth_provider.dart';
import 'package:oasis/router/app_routes.dart';
import 'package:oasis/services/supabase_service.dart';

class LoginPage extends HookConsumerWidget {
  const LoginPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final emailController = useTextEditingController(
      text: SupabaseService.isSimulated ? 'demo@oasis.test' : '',
    );
    final passwordController = useTextEditingController(
      text: SupabaseService.isSimulated ? 'password' : '',
    );
    final isLoading = useState(false);
    final formKey = useMemoized(GlobalKey<FormState>.new);

    Future<void> handleLogin() async {
      if (isLoading.value) return;
      if (!(formKey.currentState?.validate() ?? false)) return;

      isLoading.value = true;
      try {
        await ref.read(authControllerProvider.notifier).signIn(
              emailController.text.trim(),
              passwordController.text,
            );
        if (context.mounted) {
          context.go(AppRoutePath.dashboard);
        }
      } catch (error) {
        if (!context.mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erreur de connexion : $error'),
            showCloseIcon: true,
          ),
        );
      } finally {
        isLoading.value = false;
      }
    }

    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      body: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              colorScheme.primary.withValues(alpha: 0.12),
              colorScheme.surface,
            ],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 960),
              child: LayoutBuilder(
                builder: (context, layoutConstraints) {
                  final isWide = layoutConstraints.maxWidth >= 840;

                  final formCard = Card(
                    child: Padding(
                      padding: const EdgeInsets.all(32),
                      child: Form(
                        key: formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              'Bienvenue sur ${AppConfig.brandName}',
                              style: Theme.of(context).textTheme.headlineMedium,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Connectez-vous pour piloter vos modules, vos equipes et vos flux financiers en toute serenite.',
                              style: Theme.of(context).textTheme.bodyMedium,
                            ),
                            const SizedBox(height: 24),
                            Text(
                              'Vos donnees sont chiffrees et isolees par societe (multi-tenant).',
                              style: Theme.of(context)
                                  .textTheme
                                  .bodySmall
                                  ?.copyWith(
                                    color: colorScheme.secondary,
                                    fontWeight: FontWeight.w600,
                                  ),
                            ),
                            const SizedBox(height: 32),
                            TextFormField(
                              controller: emailController,
                              decoration: const InputDecoration(
                                labelText: 'Adresse e-mail',
                                prefixIcon: Icon(Icons.alternate_email),
                              ),
                              keyboardType: TextInputType.emailAddress,
                              validator: (value) =>
                                  (value == null || value.isEmpty)
                                      ? 'Champ requis'
                                      : null,
                            ),
                            const SizedBox(height: 16),
                            TextFormField(
                              controller: passwordController,
                              decoration: const InputDecoration(
                                labelText: 'Mot de passe',
                                prefixIcon: Icon(Icons.lock_outline),
                              ),
                              obscureText: true,
                              validator: (value) =>
                                  (value == null || value.isEmpty)
                                      ? 'Champ requis'
                                      : null,
                            ),
                            if (SupabaseService.isSimulated) ...[
                              const SizedBox(height: 16),
                              Container(
                                padding: const EdgeInsets.all(16),
                                decoration: BoxDecoration(
                                  color: colorScheme.secondaryContainer
                                      .withValues(alpha: 0.6),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Icon(
                                      Icons.info_outline,
                                      color: colorScheme.onSecondaryContainer,
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Text(
                                        "Mode demo : utilisez les identifiants pre-remplis ou n'importe quelle combinaison pour explorer Oasis.",
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodySmall
                                            ?.copyWith(
                                              color: colorScheme
                                                  .onSecondaryContainer,
                                            ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                            const SizedBox(height: 24),
                            FilledButton.icon(
                              onPressed: isLoading.value ? null : handleLogin,
                              icon: isLoading.value
                                  ? const SizedBox(
                                      height: 20,
                                      width: 20,
                                      child: CircularProgressIndicator(
                                          strokeWidth: 2),
                                    )
                                  : const Icon(Icons.login),
                              label: Text(
                                isLoading.value
                                    ? 'Connexion en cours…'
                                    : 'Se connecter',
                              ),
                            ),
                            const SizedBox(height: 16),
                            Tooltip(
                              message:
                                  'Recevoir un lien de reinitialisation par e-mail',
                              child: OutlinedButton.icon(
                                onPressed: () =>
                                    context.go(AppRoutePath.resetPassword),
                                icon: const Icon(Icons.lock_reset),
                                label: const Text('Mot de passe oublie ?'),
                              ),
                            ),
                            const SizedBox(height: 8),
                            Tooltip(
                              message:
                                  'Creer une organisation et inviter votre equipe',
                              child: TextButton.icon(
                                onPressed: () =>
                                    context.go(AppRoutePath.register),
                                icon: const Icon(Icons.arrow_forward),
                                label: const Text('Creer un compte'),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );

                  if (isWide) {
                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Expanded(child: _LoginHeroPanel()),
                        const SizedBox(width: 24),
                        Expanded(child: formCard),
                      ],
                    );
                  }

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const _LoginHeroPanel(),
                      const SizedBox(height: 24),
                      formCard,
                    ],
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _LoginHeroPanel extends StatelessWidget {
  const _LoginHeroPanel();

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: LinearGradient(
          colors: [
            colorScheme.primary.withValues(alpha: 0.08),
            colorScheme.primaryContainer.withValues(alpha: 0.3),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 28,
                backgroundColor: colorScheme.primary,
                child: Text(
                  'O',
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                        color: colorScheme.onPrimary,
                        fontWeight: FontWeight.w700,
                      ),
                ),
              ),
              const SizedBox(width: 16),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Oasis SaaS 2025',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                  Text(
                    'Console unifiee pour vos modules metiers',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 32),
          const _HeroBullet(
            icon: Icons.layers_outlined,
            title: 'Modules sur mesure',
            description:
                'Activez uniquement les briques dont votre entreprise a besoin.',
          ),
          const SizedBox(height: 18),
          const _HeroBullet(
            icon: Icons.verified_user_outlined,
            title: 'Securite multi-tenant',
            description:
                'Isolation stricte par organisation, chiffrement AES-256, audit trail.',
          ),
          const SizedBox(height: 18),
          const _HeroBullet(
            icon: Icons.auto_graph_outlined,
            title: 'Analyses temps reel',
            description:
                'Pilotage des performances et alertes intelligentes integrees.',
          ),
        ],
      ),
    );
  }
}

class _HeroBullet extends StatelessWidget {
  const _HeroBullet({
    required this.icon,
    required this.title,
    required this.description,
  });

  final IconData icon;
  final String title;
  final String description;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: colorScheme.primary.withValues(alpha: 0.12),
          ),
          padding: const EdgeInsets.all(10),
          child: Icon(icon, color: colorScheme.primary),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
              ),
              const SizedBox(height: 4),
              Text(
                description,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
