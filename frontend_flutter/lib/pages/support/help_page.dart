import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:oasis/providers/auth_provider.dart';
import 'package:oasis/providers/support_ticket_provider.dart';

class HelpPage extends HookConsumerWidget {
  const HelpPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authControllerProvider);
    final messageController = useTextEditingController();
    final emailController = useTextEditingController(text: auth?.email ?? '');
    final kind = useState('feedback');
    final isSubmitting = useState(false);

    Future<void> submit() async {
      final message = messageController.text.trim();
      if (message.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Merci de décrire votre demande.')),
        );
        return;
      }
      if (isSubmitting.value) return;

      isSubmitting.value = true;
      try {
        await ref.read(supportTicketControllerProvider).submit(
              kind: kind.value,
              message: message,
              email: emailController.text.trim().isEmpty
                  ? null
                  : emailController.text.trim(),
            );
        if (!context.mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Merci, nous revenons vers vous rapidement.'),
          ),
        );
        Navigator.of(context).pop();
      } catch (error) {
        if (!context.mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Envoi impossible: $error')),
        );
      } finally {
        isSubmitting.value = false;
      }
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Besoin d\'aide ?')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'FAQ & Support',
                style: Theme.of(context)
                    .textTheme
                    .titleLarge
                    ?.copyWith(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 8),
              const Text(
                'Envoyez-nous un message pour obtenir un accompagnement personnalisé.',
              ),
              const SizedBox(height: 24),
              DropdownButtonFormField<String>(
                initialValue: kind.value,
                decoration: const InputDecoration(
                  labelText: 'Type de demande',
                  prefixIcon: Icon(Icons.topic_outlined),
                ),
                items: const [
                  DropdownMenuItem(
                    value: 'feedback',
                    child: Text('Feedback'),
                  ),
                  DropdownMenuItem(
                    value: 'demo',
                    child: Text('Demander une démo'),
                  ),
                  DropdownMenuItem(
                    value: 'issue',
                    child: Text('Signaler un problème'),
                  ),
                ],
                onChanged: (value) => kind.value = value ?? 'feedback',
              ),
              const SizedBox(height: 16),
              TextField(
                controller: emailController,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(
                  labelText: 'Email de contact (optionnel)',
                  prefixIcon: Icon(Icons.alternate_email),
                ),
              ),
              const SizedBox(height: 16),
              Expanded(
                child: TextField(
                  controller: messageController,
                  minLines: 6,
                  maxLines: null,
                  decoration: const InputDecoration(
                    labelText: 'Message',
                    alignLabelWithHint: true,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: isSubmitting.value ? null : submit,
                  icon: isSubmitting.value
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.send_outlined),
                  label: Text(
                    isSubmitting.value ? 'Envoi en cours…' : 'Envoyer',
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
