import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:oasis/modules/products/presentation/providers/products_provider.dart';
import 'package:oasis/services/supabase_service.dart';

class ProductEditPage extends HookConsumerWidget {
  const ProductEditPage({super.key, this.productId});

  final String? productId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isEditing = productId != null;
    final formKey = useMemoized(GlobalKey<FormState>.new);
    final type = useState('product');
    final active = useState(true);
    final nameController = useTextEditingController();
    final descriptionController = useTextEditingController();
    final priceController = useTextEditingController();
    final taxController = useTextEditingController(text: '20');
    final skuController = useTextEditingController();
    final loading = useState(false);

    final productFuture = useMemoized<Future<Map<String, dynamic>?>>(() async {
      if (productId == null) return null;
      final response = await SupabaseService.client
          .from('products')
          .select(
              'id, name, description, type, price_ht, tax_rate, sku, active')
          .eq('id', productId!)
          .maybeSingle();
      return SupabaseService.dataMap(response);
    }, [productId]);
    final snapshot = useFuture(productFuture);

    useEffect(() {
      final data = snapshot.data;
      if (data == null) return null;
      nameController.text = data['name'] as String? ?? '';
      descriptionController.text = data['description'] as String? ?? '';
      priceController.text = (data['price_ht'] as num?)?.toString() ?? '';
      taxController.text = (data['tax_rate'] as num?)?.toString() ?? '0';
      skuController.text = data['sku'] as String? ?? '';
      type.value = data['type'] as String? ?? 'product';
      active.value = data['active'] as bool? ?? true;
      return null;
    }, [snapshot.data]);

    Future<void> handleSave() async {
      if (loading.value) return;
      if (!(formKey.currentState?.validate() ?? false)) return;

      final priceHt =
          double.tryParse(priceController.text.replaceAll(',', '.'));
      final taxRate = double.tryParse(taxController.text.replaceAll(',', '.'));

      if (priceHt == null || taxRate == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Prix et TVA doivent etre numeriques.')),
        );
        return;
      }

      loading.value = true;
      try {
        final payload = {
          'name': nameController.text.trim(),
          'description': descriptionController.text.trim().isEmpty
              ? null
              : descriptionController.text.trim(),
          'type': type.value,
          'price_ht': priceHt,
          'tax_rate': taxRate,
          'sku': skuController.text.trim().isEmpty
              ? null
              : skuController.text.trim(),
          'active': active.value,
        };

        if (isEditing) {
          await SupabaseService.client
              .from('products')
              .update(payload)
              .eq('id', productId!);
        } else {
          final orgId = SupabaseService.client.auth.currentSession?.user
              .userMetadata?['org_id'] as String?;
          if (orgId == null) {
            throw Exception('Aucune organisation active detectee.');
          }
          payload['org_id'] = orgId;
          await SupabaseService.client.from('products').insert(payload);
        }

        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
                content:
                    Text(isEditing ? 'Produit mis a jour' : 'Produit cree')),
          );
          ref.invalidate(productsProvider);
          Navigator.of(context).pop(true);
        }
      } catch (error) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Erreur lors de la sauvegarde: $error')),
          );
        }
      } finally {
        loading.value = false;
      }
    }

    return Scaffold(
      appBar: AppBar(
          title: Text(isEditing ? 'Modifier un produit' : 'Nouveau produit')),
      body: snapshot.connectionState == ConnectionState.waiting && isEditing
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
                            value: 'product', child: Text('Produit')),
                        DropdownMenuItem(
                            value: 'service', child: Text('Service')),
                      ],
                      onChanged: (value) => type.value = value ?? 'product',
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: nameController,
                      decoration: const InputDecoration(labelText: 'Nom'),
                      validator: (value) => (value == null || value.isEmpty)
                          ? 'Champ requis'
                          : null,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: descriptionController,
                      decoration:
                          const InputDecoration(labelText: 'Description'),
                      maxLines: 3,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: priceController,
                      decoration: const InputDecoration(labelText: 'Prix HT'),
                      keyboardType: TextInputType.number,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: taxController,
                      decoration: const InputDecoration(labelText: 'TVA (%)'),
                      keyboardType: TextInputType.number,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: skuController,
                      decoration: const InputDecoration(labelText: 'SKU'),
                    ),
                    const SizedBox(height: 16),
                    SwitchListTile(
                      value: active.value,
                      onChanged: (value) => active.value = value,
                      title: const Text('Produit actif'),
                    ),
                    const SizedBox(height: 24),
                    Align(
                      alignment: Alignment.centerRight,
                      child: FilledButton.icon(
                        onPressed: loading.value ? null : handleSave,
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
