import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:oasis/providers/auth_provider.dart';
import 'package:oasis/router/app_routes.dart';
import 'package:oasis/widgets/legal_reference_links.dart';

class ResetPasswordPage extends HookConsumerWidget {
  const ResetPasswordPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final emailController = useTextEditingController();
    final isLoading = useState(false);
    final formKey = useMemoized(GlobalKey<FormState>.new);
    final colorScheme = Theme.of(context).colorScheme;

    Future<void> handleReset() async {
      if (isLoading.value) return;
      if (!(formKey.currentState?.validate() ?? false)) return;

      FocusScope.of(context).unfocus();
      isLoading.value = true;
      try {
        await ref
            .read(authControllerProvider.notifier)
            .resetPassword(emailController.text.trim());
        if (!context.mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Si un compte existe, un e-mail de reinitialisation vient d\'etre envoye.',
            ),
          ),
        );
        context.go(AppRoutePath.login);
      } catch (error) {
        if (!context.mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Impossible d\'envoyer le lien: $error')),
        );
      } finally {
        isLoading.value = false;
      }
    }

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
              constraints: const BoxConstraints(maxWidth: 440),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(32),
                  child: Form(
                    key: formKey,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          'Reinitialiser votre mot de passe',
                          style: Theme.of(context)
                              .textTheme
                              .headlineSmall
                              ?.copyWith(fontWeight: FontWeight.w600),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'Indiquez l\'adresse e-mail associee a votre compte. Nous vous enverrons un lien de reinitialisation.',
                        ),
                        const SizedBox(height: 24),
                        TextFormField(
                          controller: emailController,
                          decoration: const InputDecoration(
                            labelText: 'Adresse e-mail professionnelle',
                            prefixIcon: Icon(Icons.alternate_email),
                          ),
                          keyboardType: TextInputType.emailAddress,
                          validator: (value) =>
                              (value == null || value.trim().isEmpty)
                                  ? 'Champ requis'
                                  : null,
                        ),
                        const SizedBox(height: 24),
                        FilledButton.icon(
                          onPressed: isLoading.value ? null : handleReset,
                          icon: isLoading.value
                              ? const SizedBox(
                                  height: 20,
                                  width: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                              : const Icon(Icons.forward_to_inbox_outlined),
                          label: Text(
                            isLoading.value
                                ? 'Envoi en cours...'
                                : 'Envoyer le lien',
                          ),
                        ),
                        const SizedBox(height: 16),
                        Align(
                          alignment: Alignment.centerLeft,
                          child: TextButton.icon(
                            onPressed: () => context.go(AppRoutePath.login),
                            icon: const Icon(Icons.arrow_back),
                            label: const Text('Retour a la connexion'),
                          ),
                        ),
                        const Divider(height: 32),
                        const LegalReferenceLinks(
                          wrapAlignment: WrapAlignment.start,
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
