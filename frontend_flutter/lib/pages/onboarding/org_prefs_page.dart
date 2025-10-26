import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:oasis/providers/auth_provider.dart';
import 'package:oasis/router/app_routes.dart';
import 'package:oasis/services/organisation_service.dart';

class OrgPrefsPage extends HookConsumerWidget {
  const OrgPrefsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final formKey = useMemoized(GlobalKey<FormState>.new);
    final language = useState('fr-FR');
    final timezone = useState('Europe/Paris');
    final legalController = useTextEditingController();
    final notifications = useState(true);
    final aiAutomation = useState(false);
    final isSubmitting = useState(false);

    Future<void> handleFinish() async {
      if (isSubmitting.value) return;
      if (!(formKey.currentState?.validate() ?? false)) return;

      formKey.currentState?.save();
      FocusScope.of(context).unfocus();

      final auth = ref.read(authControllerProvider);
      final orgId = auth?.orgId;
      if (orgId == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Organisation introuvable. Reprenez l\'etape precedente.',
            ),
          ),
        );
        context.go(AppRoutePath.onboardingOrgCreate);
        return;
      }

      isSubmitting.value = true;
      try {
        await OrganisationService.updateOrganisationSettings(
          orgId: orgId,
          language: language.value,
          timezone: timezone.value,
          legalMentions: legalController.text.trim(),
          notificationsEnabled: notifications.value,
          aiAutomationEnabled: aiAutomation.value,
        );

        await ref.read(authControllerProvider.notifier).refreshSession();

        if (!context.mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Preferences enregistrees.'),
          ),
        );
        context.go(AppRoutePath.dashboard);
      } catch (error, stackTrace) {
        debugPrint('OrgPrefsPage error: $error\n$stackTrace');
        if (!context.mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Enregistrement impossible: $error')),
        );
      } finally {
        isSubmitting.value = false;
      }
    }

    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      body: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              colorScheme.primary.withValues(alpha: 0.08),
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
              constraints: const BoxConstraints(maxWidth: 720),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(32),
                  child: Form(
                    key: formKey,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Preferences organisation',
                          style: Theme.of(context).textTheme.headlineSmall,
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'Configurez les reglages par defaut de vos equipes avant de rejoindre le tableau de bord.',
                        ),
                        const SizedBox(height: 24),
                        DropdownButtonFormField<String>(
                          initialValue: language.value,
                          decoration: const InputDecoration(
                            labelText: 'Langue par defaut',
                            prefixIcon: Icon(Icons.language_outlined),
                          ),
                          items: const [
                            DropdownMenuItem(
                              value: 'fr-FR',
                              child: Text('fr-FR - Francais'),
                            ),
                            DropdownMenuItem(
                              value: 'en-US',
                              child: Text('en-US - Anglais'),
                            ),
                            DropdownMenuItem(
                              value: 'es-ES',
                              child: Text('es-ES - Espagnol'),
                            ),
                          ],
                          onChanged: (value) {
                            if (value != null) language.value = value;
                          },
                          onSaved: (value) {
                            if (value != null) language.value = value;
                          },
                        ),
                        const SizedBox(height: 16),
                        DropdownButtonFormField<String>(
                          initialValue: timezone.value,
                          decoration: const InputDecoration(
                            labelText: 'Fuseau horaire',
                            prefixIcon: Icon(Icons.schedule_outlined),
                          ),
                          items: const [
                            DropdownMenuItem(
                              value: 'Europe/Paris',
                              child: Text('Europe/Paris'),
                            ),
                            DropdownMenuItem(
                              value: 'Europe/Brussels',
                              child: Text('Europe/Brussels'),
                            ),
                            DropdownMenuItem(
                              value: 'Europe/London',
                              child: Text('Europe/London'),
                            ),
                            DropdownMenuItem(
                              value: 'America/New_York',
                              child: Text('America/New_York'),
                            ),
                          ],
                          onChanged: (value) {
                            if (value != null) timezone.value = value;
                          },
                          onSaved: (value) {
                            if (value != null) timezone.value = value;
                          },
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: legalController,
                          decoration: const InputDecoration(
                            labelText: 'Mentions legales',
                            alignLabelWithHint: true,
                            prefixIcon: Icon(Icons.article_outlined),
                          ),
                          maxLines: 4,
                          validator: (value) =>
                              (value == null || value.trim().isEmpty)
                                  ? 'Champ requis'
                                  : null,
                        ),
                        const SizedBox(height: 16),
                        SwitchListTile.adaptive(
                          value: notifications.value,
                          onChanged: (value) => notifications.value = value,
                          title: const Text(
                            'Activer les notifications d\'activite critiques',
                          ),
                          subtitle: const Text(
                            'Alertes envoyees aux administrateurs et proprietaires.',
                          ),
                          contentPadding: EdgeInsets.zero,
                        ),
                        SwitchListTile.adaptive(
                          value: aiAutomation.value,
                          onChanged: (value) => aiAutomation.value = value,
                          title: const Text('Activer les automatisations IA'),
                          subtitle: const Text(
                            'Automatisations pour la facturation et le suivi clients.',
                          ),
                          contentPadding: EdgeInsets.zero,
                        ),
                        const SizedBox(height: 28),
                        Row(
                          children: [
                            OutlinedButton.icon(
                              onPressed: () =>
                                  context.go(AppRoutePath.onboardingOrgCreate),
                              icon: const Icon(Icons.arrow_back),
                              label: const Text('Retour'),
                            ),
                            const Spacer(),
                            FilledButton.icon(
                              onPressed:
                                  isSubmitting.value ? null : handleFinish,
                              icon: isSubmitting.value
                                  ? const SizedBox(
                                      height: 18,
                                      width: 18,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                      ),
                                    )
                                  : const Icon(Icons.check_circle_outline),
                              label: Text(isSubmitting.value
                                  ? 'Finalisation...'
                                  : 'Terminer'),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
