import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:oasis/modules/clients/presentation/providers/clients_provider.dart';
import 'package:oasis/services/supabase_service.dart';

class ClientEditPage extends HookConsumerWidget {
  const ClientEditPage({super.key, this.clientId});

  final String? clientId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isEditing = clientId != null;
    final formKey = useMemoized(GlobalKey<FormState>.new);
    final type = useState('b2b');
    final companyController = useTextEditingController();
    final firstNameController = useTextEditingController();
    final lastNameController = useTextEditingController();
    final emailController = useTextEditingController();
    final phoneController = useTextEditingController();
    final billingAddressController = useTextEditingController();
    final notesController = useTextEditingController();
    final loading = useState(false);

    final clientFuture = useMemoized<Future<Map<String, dynamic>?>>(() async {
      if (clientId == null) return null;
      final response = await SupabaseService.client
          .from('clients')
          .select(
              'id, type, company, first_name, last_name, email, phone, billing_address, notes')
          .eq('id', clientId!)
          .maybeSingle();
      return SupabaseService.dataMap(response);
    }, [clientId]);
    final clientSnapshot = useFuture(clientFuture);

    useEffect(() {
      final data = clientSnapshot.data;
      if (data == null) return null;
      type.value =
          (data['type'] as String?)?.toLowerCase() == 'b2c' ? 'b2c' : 'b2b';
      companyController.text = data['company'] as String? ?? '';
      firstNameController.text = data['first_name'] as String? ?? '';
      lastNameController.text = data['last_name'] as String? ?? '';
      emailController.text = data['email'] as String? ?? '';
      phoneController.text = data['phone'] as String? ?? '';
      billingAddressController.text = (data['billing_address']
              as Map<String, dynamic>?)?['line1'] as String? ??
          '';
      notesController.text = data['notes'] as String? ?? '';
      return null;
    }, [clientSnapshot.data]);

    Future<void> handleSubmit() async {
      if (loading.value) return;
      if (!(formKey.currentState?.validate() ?? false)) return;

      loading.value = true;
      try {
        final payload = {
          'type': type.value,
          'company': companyController.text.trim().isEmpty
              ? null
              : companyController.text.trim(),
          'first_name': firstNameController.text.trim().isEmpty
              ? null
              : firstNameController.text.trim(),
          'last_name': lastNameController.text.trim().isEmpty
              ? null
              : lastNameController.text.trim(),
          'email': emailController.text.trim(),
          'phone': phoneController.text.trim().isEmpty
              ? null
              : phoneController.text.trim(),
          'billing_address': {
            'line1': billingAddressController.text.trim(),
          },
          'notes': notesController.text.trim().isEmpty
              ? null
              : notesController.text.trim(),
        };

        if (isEditing) {
          await SupabaseService.client
              .from('clients')
              .update(payload)
              .eq('id', clientId!);
        } else {
          final orgId = SupabaseService.client.auth.currentSession?.user
              .userMetadata?['org_id'] as String?;
          if (orgId == null) {
            throw Exception('Aucune organisation active detectee.');
          }
          payload['org_id'] = orgId;
          await SupabaseService.client.from('clients').insert(payload);
        }

        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
                content: Text(isEditing ? 'Client mis a jour' : 'Client cree')),
          );
          ref.invalidate(clientsProvider);
          Navigator.of(context).pop(true);
        }
      } catch (error) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Erreur lors de l\'enregistrement: $error')),
          );
        }
      } finally {
        loading.value = false;
      }
    }

    return Scaffold(
      appBar: AppBar(
          title: Text(isEditing ? 'Modifier le client' : 'Nouveau client')),
      body: clientSnapshot.connectionState == ConnectionState.waiting &&
              isEditing
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Form(
                key: formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    DropdownButtonFormField<String>(
                      initialValue: type.value,
                      decoration: const InputDecoration(labelText: 'Type'),
                      items: const [
                        DropdownMenuItem(
                            value: 'b2b', child: Text('B2B - Entreprise')),
                        DropdownMenuItem(
                            value: 'b2c', child: Text('B2C - Particulier')),
                      ],
                      onChanged: (value) => type.value = value ?? 'b2b',
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: companyController,
                      decoration:
                          const InputDecoration(labelText: 'Raison sociale'),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            controller: firstNameController,
                            decoration:
                                const InputDecoration(labelText: 'Prenom'),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: TextFormField(
                            controller: lastNameController,
                            decoration: const InputDecoration(labelText: 'Nom'),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: emailController,
                      decoration: const InputDecoration(labelText: 'Email'),
                      validator: (value) => (value == null || value.isEmpty)
                          ? 'Champ requis'
                          : null,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: phoneController,
                      decoration: const InputDecoration(labelText: 'Telephone'),
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: billingAddressController,
                      decoration: const InputDecoration(
                          labelText: 'Adresse de facturation'),
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: notesController,
                      decoration:
                          const InputDecoration(labelText: 'Notes internes'),
                      maxLines: 3,
                    ),
                    const SizedBox(height: 24),
                    Align(
                      alignment: Alignment.centerRight,
                      child: FilledButton.icon(
                        onPressed: loading.value ? null : handleSubmit,
                        icon: loading.value
                            ? const SizedBox(
                                width: 16,
                                height: 16,
                                child:
                                    CircularProgressIndicator(strokeWidth: 2))
                            : const Icon(Icons.save_outlined),
                        label: Text(loading.value
                            ? 'Enregistrement...'
                            : 'Enregistrer'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}
