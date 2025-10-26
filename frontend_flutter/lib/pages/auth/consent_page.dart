import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:oasis/providers/auth_provider.dart';
import 'package:oasis/providers/consent_provider.dart';
import 'package:oasis/router/app_routes.dart';
import 'package:oasis/widgets/legal_reference_links.dart';

class ConsentPage extends HookConsumerWidget {
  const ConsentPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final terms = useState(false);
    final privacy = useState(false);
    final marketing = useState(false);
    final ai = useState(true);
    final loading = useState(false);
    final errorMessage = useState<String?>(null);
    final consentAsync = ref.watch(consentProvider);

    final consentData = consentAsync.asData?.value;
    useEffect(() {
      if (consentData != null) {
        terms.value = consentData.acceptedTerms;
        privacy.value = consentData.acceptedPrivacy;
        marketing.value = consentData.marketing;
        ai.value = consentData.aiAutomation;
      }
      return null;
    }, [consentData]);

    Future<void> accept() async {
      if (loading.value) return;
      errorMessage.value = null;

      if (!terms.value || !privacy.value) {
        errorMessage.value =
            'Vous devez accepter les conditions d\'utilisation et la politique de confidentialite.';
        return;
      }

      loading.value = true;
      try {
        await ref.read(consentControllerProvider).accept(
              acceptedTerms: terms.value,
              acceptedPrivacy: privacy.value,
              marketing: marketing.value,
              ai: ai.value,
            );
        if (!context.mounted) return;

        // Rafraîchir la session
        await ref.read(authControllerProvider.notifier).refreshSession();
        if (!context.mounted) return;

        // Attendre un peu pour que Supabase enregistre les données
        await Future.delayed(const Duration(milliseconds: 500));

        // Rafraîchir le provider consent
        ref.invalidate(consentProvider);
        if (!context.mounted) return;

        // Maintenant naviguer vers le dashboard
        context.go(AppRoutePath.dashboard);
      } catch (error) {
        errorMessage.value = error.toString();
      } finally {
        loading.value = false;
      }
    }

    Future<void> refuse() async {
      await ref.read(consentControllerProvider).refuse(reason: 'user_declined');
      await ref.read(authControllerProvider.notifier).signOut();
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Consentement RGPD')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: Card(
            margin: const EdgeInsets.all(24),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  return SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Bienvenue dans Oasis',
                          style: Theme.of(context).textTheme.headlineSmall,
                        ),
                        const SizedBox(height: 12),
                        const Text(
                          'Pour utiliser la plateforme, confirmez que vous acceptez nos engagements juridiques. '
                          'Vous pouvez aussi choisir les options marketing et IA locale.',
                        ),
                        const SizedBox(height: 16),
                        const LegalReferenceLinks(),
                        const SizedBox(height: 16),
                        CheckboxListTile(
                          value: terms.value,
                          onChanged: (value) => terms.value = value ?? false,
                          controlAffinity: ListTileControlAffinity.leading,
                          title: const Text(
                              'J\'accepte les Conditions d\'utilisation.'),
                        ),
                        CheckboxListTile(
                          value: privacy.value,
                          onChanged: (value) => privacy.value = value ?? false,
                          controlAffinity: ListTileControlAffinity.leading,
                          title: const Text(
                              'J\'accepte la Politique de confidentialite.'),
                        ),
                        CheckboxListTile(
                          value: marketing.value,
                          onChanged: (value) =>
                              marketing.value = value ?? false,
                          controlAffinity: ListTileControlAffinity.leading,
                          title: const Text(
                              'Je souhaite recevoir des communications marketing.'),
                        ),
                        CheckboxListTile(
                          value: ai.value,
                          onChanged: (value) => ai.value = value ?? true,
                          controlAffinity: ListTileControlAffinity.leading,
                          title: const Text(
                              'J\'autorise l\'IA locale a automatiser certaines actions.'),
                        ),
                        const SizedBox(height: 12),
                        consentAsync.when(
                          loading: () => const LinearProgressIndicator(),
                          data: (_) => const SizedBox.shrink(),
                          error: (_, __) => const SizedBox.shrink(),
                        ),
                        if (errorMessage.value != null) ...[
                          const SizedBox(height: 8),
                          Text(
                            errorMessage.value!,
                            style: TextStyle(
                              color: Theme.of(context).colorScheme.error,
                            ),
                          ),
                        ],
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            Expanded(
                              child: FilledButton(
                                onPressed: loading.value ? null : accept,
                                child: loading.value
                                    ? const SizedBox(
                                        height: 18,
                                        width: 18,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                        ),
                                      )
                                    : const Text('Accepter et continuer'),
                              ),
                            ),
                            const SizedBox(width: 12),
                            OutlinedButton(
                              onPressed: refuse,
                              child: const Text('Refuser'),
                            ),
                          ],
                        ),
                      ],
                    ),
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
