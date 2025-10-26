import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:oasis/providers/auth_provider.dart';
import 'package:oasis/services/supabase_service.dart';

class VerifyEmailPage extends HookConsumerWidget {
  const VerifyEmailPage({super.key});

  static final _emailRegex =
      RegExp(r'^[^@]+@[^@]+\.[^@]+', caseSensitive: false);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authControllerProvider);
    final initialEmail = auth?.email;
    final emailController = useTextEditingController(
      text: initialEmail != null && _emailRegex.hasMatch(initialEmail)
          ? initialEmail
          : '',
    );
    final isSubmitting = useState(false);

    Future<void> resend() async {
      if (isSubmitting.value) return;
      final email = emailController.text.trim();
      if (!_emailRegex.hasMatch(email)) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Adresse e-mail invalide.')),
        );
        return;
      }

      if (SupabaseService.isSimulated) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Simulation: aucun e-mail envoye.')),
        );
        return;
      }

      isSubmitting.value = true;
      try {
        await ref.read(authControllerProvider.notifier).resendEmail(email);
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'E-mail de confirmation renvoye a $email.',
              ),
            ),
          );
        }
      } catch (error) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Envoi impossible: $error'),
            ),
          );
        }
      } finally {
        isSubmitting.value = false;
      }
    }

    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Verifier votre e-mail')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 440),
          child: Card(
            margin: const EdgeInsets.all(24),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.mark_email_read,
                        size: 48,
                        color: colorScheme.primary,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'Un e-mail de verification vous a ete envoye.',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Cliquez sur le lien contenu dans le message pour activer votre compte puis actualisez la page.',
                  ),
                  const SizedBox(height: 24),
                  TextFormField(
                    controller: emailController,
                    decoration: const InputDecoration(
                      labelText: 'Adresse e-mail',
                      prefixIcon: Icon(Icons.alternate_email),
                      helperText:
                          'Modifiez l\'adresse si vous avez utilise une autre boite.',
                    ),
                    keyboardType: TextInputType.emailAddress,
                  ),
                  const SizedBox(height: 24),
                  FilledButton.icon(
                    onPressed: isSubmitting.value ? null : resend,
                    icon: isSubmitting.value
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.send_outlined),
                    label: Text(
                      isSubmitting.value
                          ? 'Renvoi en cours...'
                          : 'Renvoyer le lien',
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
