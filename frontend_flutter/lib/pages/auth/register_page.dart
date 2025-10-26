import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:oasis/app_config.dart';
import 'package:oasis/providers/auth_provider.dart';
import 'package:oasis/router/app_routes.dart';
import 'package:oasis/services/supabase_service.dart';
import 'package:oasis/widgets/legal_reference_links.dart';

class RegisterPage extends HookConsumerWidget {
  const RegisterPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final fullNameController = useTextEditingController();
    final emailController = useTextEditingController(
      text: SupabaseService.isSimulated ? 'demo@oasis.dev' : '',
    );
    final passwordController = useTextEditingController(
      text: SupabaseService.isSimulated ? 'password' : '',
    );
    final confirmController = useTextEditingController(
      text: SupabaseService.isSimulated ? 'password' : '',
    );
    final isLoading = useState(false);
    final formKey = useMemoized(GlobalKey<FormState>.new);

    Future<void> handleRegister() async {
      if (isLoading.value) return;
      if (!(formKey.currentState?.validate() ?? false)) return;
      if (passwordController.text != confirmController.text) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text('Les mots de passe doivent correspondre.')),
        );
        return;
      }

      isLoading.value = true;
      try {
        await ref.read(authControllerProvider.notifier).register(
              emailController.text.trim(),
              passwordController.text,
              fullName: fullNameController.text.trim().isEmpty
                  ? null
                  : fullNameController.text.trim(),
            );
        if (SupabaseService.isSimulated) {
          if (context.mounted) context.go(AppRoutePath.dashboard);
        } else {
          if (context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text(
                    'Un e-mail de confirmation vous a ete envoye. Validez votre adresse.'),
              ),
            );
            context.go(AppRoutePath.verifyEmail);
          }
        }
      } catch (error) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Inscription impossible: $error')),
          );
        }
      } finally {
        isLoading.value = false;
      }
    }

    final colorScheme = Theme.of(context).colorScheme;
    final form = _RegisterForm(
      formKey: formKey,
      fullNameController: fullNameController,
      emailController: emailController,
      passwordController: passwordController,
      confirmController: confirmController,
      isLoading: isLoading.value,
      onSubmit: handleRegister,
    );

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
                builder: (context, constraints) {
                  final isWide = constraints.maxWidth >= 840;
                  if (isWide) {
                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Expanded(child: RegisterHeroPanel()),
                        const SizedBox(width: 24),
                        Expanded(child: form),
                      ],
                    );
                  }
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const RegisterHeroPanel(),
                      const SizedBox(height: 24),
                      form,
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

class _RegisterForm extends StatelessWidget {
  const _RegisterForm({
    required this.formKey,
    required this.fullNameController,
    required this.emailController,
    required this.passwordController,
    required this.confirmController,
    required this.isLoading,
    required this.onSubmit,
  });

  final GlobalKey<FormState> formKey;
  final TextEditingController fullNameController;
  final TextEditingController emailController;
  final TextEditingController passwordController;
  final TextEditingController confirmController;
  final bool isLoading;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Form(
          key: formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Creer un compte ${AppConfig.brandName}',
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: 8),
              Text(
                'Creez votre organisation et activez vos premiers modules.',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 24),
              TextFormField(
                controller: fullNameController,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(
                  labelText: 'Nom complet',
                  prefixIcon: Icon(Icons.badge_outlined),
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: emailController,
                decoration: const InputDecoration(
                  labelText: 'Adresse e-mail professionnelle',
                  prefixIcon: Icon(Icons.alternate_email),
                ),
                keyboardType: TextInputType.emailAddress,
                validator: (value) =>
                    (value == null || value.isEmpty) ? 'Champ requis' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: passwordController,
                decoration: const InputDecoration(
                  labelText: 'Mot de passe',
                  helperText: '8 caracteres minimum avec lettres et chiffres.',
                  prefixIcon: Icon(Icons.lock_outline),
                ),
                obscureText: true,
                validator: (value) => (value != null && value.length >= 8)
                    ? null
                    : '8 caracteres minimum',
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: confirmController,
                decoration: const InputDecoration(
                  labelText: 'Confirmez le mot de passe',
                  prefixIcon: Icon(Icons.lock_reset),
                ),
                obscureText: true,
                validator: (value) =>
                    (value == null || value.isEmpty) ? 'Champ requis' : null,
              ),
              if (SupabaseService.isSimulated) ...[
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color:
                        colorScheme.secondaryContainer.withValues(alpha: 0.6),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(Icons.info_outline,
                          color: colorScheme.onSecondaryContainer),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'Mode demo: conservez les valeurs pre-remplies ou utilisez n\'importe quel couple e-mail / mot de passe pour tester Oasis.',
                          style: Theme.of(context)
                              .textTheme
                              .bodySmall
                              ?.copyWith(
                                  color: colorScheme.onSecondaryContainer),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 24),
              const LegalReferenceLinks(),
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: isLoading ? null : onSubmit,
                icon: isLoading
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.person_add_alt_1_outlined),
                label: Text(
                    isLoading ? 'Creation en cours...' : 'Creer mon compte'),
              ),
              const SizedBox(height: 16),
              Align(
                alignment: Alignment.centerLeft,
                child: Tooltip(
                  message: 'Retourner a la connexion.',
                  child: TextButton.icon(
                    onPressed: () => context.go(AppRoutePath.login),
                    icon: const Icon(Icons.arrow_back),
                    label: const Text('Deja inscrit ? Se connecter'),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class RegisterHeroPanel extends StatelessWidget {
  const RegisterHeroPanel({super.key});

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
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _HeroHeader(),
          SizedBox(height: 32),
          HeroBullet(
            icon: Icons.rocket_launch_outlined,
            title: 'Onboarding guide',
            description:
                'Un assistant vous aide a paramettrer votre organisation et a inviter vos collaborateurs.',
          ),
          SizedBox(height: 20),
          HeroBullet(
            icon: Icons.security_outlined,
            title: 'Isolation multi-tenant',
            description:
                'Chaque compte dispose d\'une base securisee, prete pour la production.',
          ),
          SizedBox(height: 20),
          HeroBullet(
            icon: Icons.layers_outlined,
            title: 'Catalogue freemium',
            description:
                'Activez les modules gratuits puis evoluez vers les offres premium selon vos besoins.',
          ),
        ],
      ),
    );
  }
}

class _HeroHeader extends StatelessWidget {
  const _HeroHeader();

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Row(
      children: [
        CircleAvatar(
          radius: 30,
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
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Bienvenue sur ${AppConfig.brandName}',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
              ),
              Text(
                'Plateforme modulaire pour equipes ambitieuses.',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class HeroBullet extends StatelessWidget {
  const HeroBullet({
    super.key,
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
