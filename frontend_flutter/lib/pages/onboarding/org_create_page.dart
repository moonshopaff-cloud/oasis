import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:oasis/providers/auth_provider.dart';
import 'package:oasis/router/app_routes.dart';
import 'package:oasis/services/organisation_service.dart';

class OrgCreatePage extends HookConsumerWidget {
  const OrgCreatePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final formKey = useMemoized(GlobalKey<FormState>.new);
    final nameController = useTextEditingController();
    final siretController = useTextEditingController();
    final vatController = useTextEditingController();
    final currency = useState('EUR');
    final isSubmitting = useState(false);

    Future<void> handleContinue() async {
      if (isSubmitting.value) return;
      if (!(formKey.currentState?.validate() ?? false)) return;

      formKey.currentState?.save();
      FocusScope.of(context).unfocus();

      isSubmitting.value = true;
      try {
        final siret = siretController.text.replaceAll(RegExp(r'\s'), '');
        final vat = vatController.text.trim();
        final name = nameController.text.trim();

        await OrganisationService.createOrganisation(
          name: name,
          siret: siret,
          vatNumber: vat.isEmpty ? null : vat,
          currency: currency.value,
        );

        await ref.read(authControllerProvider.notifier).refreshSession();

        if (!context.mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Organisation creee avec succes.'),
          ),
        );
        context.go(AppRoutePath.onboardingOrgPrefs);
      } catch (error, stackTrace) {
        debugPrint('OrgCreatePage error: $error\n$stackTrace');
        if (!context.mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Creation impossible: $error')),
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
                          'Creer votre organisation',
                          style: Theme.of(context).textTheme.headlineSmall,
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'Renseignez les informations juridiques afin de generer vos documents et votre espace de travail.',
                        ),
                        const SizedBox(height: 24),
                        TextFormField(
                          controller: nameController,
                          decoration: const InputDecoration(
                            labelText: 'Nom de l\'entreprise',
                            prefixIcon: Icon(Icons.apartment_outlined),
                          ),
                          textCapitalization: TextCapitalization.words,
                          validator: (value) =>
                              (value == null || value.trim().isEmpty)
                                  ? 'Champ requis'
                                  : null,
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: siretController,
                          decoration: const InputDecoration(
                            labelText: 'SIRET',
                            helperText: '14 chiffres sans espaces.',
                            prefixIcon: Icon(Icons.badge_outlined),
                          ),
                          keyboardType: TextInputType.number,
                          validator: (value) {
                            final trimmed = value?.replaceAll(' ', '') ?? '';
                            if (trimmed.length != 14 ||
                                int.tryParse(trimmed) == null) {
                              return 'SIRET invalide';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: vatController,
                          decoration: const InputDecoration(
                            labelText: 'Numero TVA',
                            prefixIcon: Icon(Icons.receipt_long_outlined),
                          ),
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'Champ requis';
                            }
                            if (value.trim().length < 5) {
                              return 'Numero TVA invalide';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 16),
                        DropdownButtonFormField<String>(
                          initialValue: currency.value,
                          decoration: const InputDecoration(
                            labelText: 'Devise par defaut',
                            prefixIcon: Icon(Icons.currency_exchange),
                          ),
                          items: const [
                            DropdownMenuItem(
                              value: 'EUR',
                              child: Text('EUR - Euro'),
                            ),
                            DropdownMenuItem(
                              value: 'USD',
                              child: Text('USD - Dollar US'),
                            ),
                            DropdownMenuItem(
                              value: 'GBP',
                              child: Text('GBP - Livre sterling'),
                            ),
                            DropdownMenuItem(
                              value: 'CHF',
                              child: Text('CHF - Franc suisse'),
                            ),
                          ],
                          onChanged: (value) {
                            if (value != null) currency.value = value;
                          },
                          onSaved: (value) {
                            if (value != null) currency.value = value;
                          },
                        ),
                        const SizedBox(height: 28),
                        Align(
                          alignment: Alignment.centerRight,
                          child: FilledButton.icon(
                            onPressed:
                                isSubmitting.value ? null : handleContinue,
                            icon: isSubmitting.value
                                ? const SizedBox(
                                    height: 18,
                                    width: 18,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                  )
                                : const Icon(Icons.arrow_forward),
                            label: Text(isSubmitting.value
                                ? 'Validation...'
                                : 'Continuer'),
                          ),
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
