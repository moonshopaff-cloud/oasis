import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:oasis/modules/clients/domain/entities/client_summary.dart';
import 'package:oasis/modules/clients/presentation/providers/clients_provider.dart';
import 'package:oasis/providers/dashboard_provider.dart';
import 'package:oasis/providers/documents_provider.dart';
import 'package:oasis/services/supabase_service.dart';

class DocumentEditor extends HookConsumerWidget {
  const DocumentEditor({super.key, required this.docType, this.documentId});

  final String docType;
  final String? documentId;

  static const Map<String, List<String>> _statusByType = {
    'quote': ['draft', 'sent', 'accepted', 'declined'],
    'order': ['draft', 'confirmed', 'fulfilled', 'cancelled'],
    'invoice': ['draft', 'issued', 'sent', 'paid', 'overdue'],
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isEditing = documentId != null;
    final formKey = useMemoized(GlobalKey<FormState>.new);
    final status = useState(_statusByType[docType]?.first ?? 'draft');
    final selectedClientId = useState<String?>(null);
    final issuedAt = useState<DateTime?>(DateTime.now());
    final dueAt = useState<DateTime?>(null);
    final notesController = useTextEditingController();
    final numberController = useTextEditingController();
    final linesState = useState<List<_LineModel>>([_LineModel()]);
    final loading = useState(false);

    final clientsAsync = ref.watch(clientsProvider);

    if (SupabaseService.isSimulated) {
      final clients = clientsAsync.maybeWhen(
        data: (value) => value,
        orElse: () => const <ClientSummary>[],
      );
      final selected = selectedClientId.value ??
          (clients.isNotEmpty ? clients.first.id : null);
      if (selectedClientId.value == null && selected != null) {
        selectedClientId.value = selected;
      }

      return Scaffold(
        appBar: AppBar(title: Text('Edition $docType (simulation)')),
        body: Form(
          key: formKey,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              DropdownButtonFormField<String>(
                initialValue: selectedClientId.value,
                decoration: const InputDecoration(labelText: 'Client'),
                items: clients
                    .map(
                      (client) => DropdownMenuItem(
                        value: client.id,
                        child: Text(client.displayName),
                      ),
                    )
                    .toList(),
                onChanged: (value) => selectedClientId.value = value,
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: status.value,
                decoration: const InputDecoration(labelText: 'Statut'),
                items: (_statusByType[docType] ?? const ['draft'])
                    .map((value) => DropdownMenuItem(
                        value: value, child: Text(value.toUpperCase())))
                    .toList(),
                onChanged: (value) => status.value = value ?? status.value,
              ),
              const SizedBox(height: 12),
              TextField(
                controller: numberController,
                decoration: const InputDecoration(labelText: 'Reference'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: notesController,
                decoration: const InputDecoration(labelText: 'Notes'),
                maxLines: 3,
              ),
              const SizedBox(height: 24),
              FilledButton(
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                        content: Text('Simulation: aucun document cree.')),
                  );
                },
                child: const Text('Enregistrer (simulation)'),
              ),
            ],
          ),
        ),
      );
    }

    final documentFuture = useMemoized<Future<Map<String, dynamic>?>>(() async {
      if (documentId == null) return null;
      final doc = await SupabaseService.client
          .from('documents')
          .select(
              'id, number, status, client_id, issued_at, due_at, meta, total_ht, total_tva, total_ttc')
          .eq('id', documentId!)
          .maybeSingle();
      final data = SupabaseService.dataMap(doc);
      if (data == null) return null;
      final lines = SupabaseService.dataList(
        await SupabaseService.client
            .from('document_lines')
            .select(
                'id, description, qty, unit_price_ht, tax_rate, discount_rate')
            .eq('document_id', documentId!),
      );
      data['lines'] = lines;
      return data;
    }, [documentId]);
    final documentSnapshot = useFuture(documentFuture);

    useEffect(() {
      final data = documentSnapshot.data;
      if (data == null) return null;
      status.value = (data['status'] as String?) ?? status.value;
      selectedClientId.value = data['client_id'] as String?;
      issuedAt.value = data['issued_at'] != null
          ? DateTime.tryParse(data['issued_at'] as String)
          : DateTime.now();
      dueAt.value = data['due_at'] != null
          ? DateTime.tryParse(data['due_at'] as String)
          : null;
      numberController.text = data['number'] as String? ?? '';
      notesController.text =
          (data['meta'] as Map<String, dynamic>?)?['conditions'] as String? ??
              '';
      final lines = (data['lines'] as List<dynamic>? ?? [])
          .map((raw) => _LineModel(
                description: raw['description'] as String? ?? '',
                qty: (raw['qty'] as num?)?.toDouble() ?? 1,
                unitPrice: (raw['unit_price_ht'] as num?)?.toDouble() ?? 0,
                taxRate: (raw['tax_rate'] as num?)?.toDouble() ?? 20,
                discountRate: (raw['discount_rate'] as num?)?.toDouble() ?? 0,
              ))
          .toList();
      if (lines.isNotEmpty) {
        linesState.value = lines;
      }
      return null;
    }, [documentSnapshot.data]);

    final amountFormatter = useMemoized(
      () => NumberFormat.currency(locale: 'fr_FR', symbol: 'EUR '),
      const [],
    );
    final dateFormatter = useMemoized(() => DateFormat('dd/MM/yyyy'), const []);

    double totalHt() =>
        linesState.value.fold(0, (sum, line) => sum + line.totalHt);
    double totalTva() =>
        linesState.value.fold(0, (sum, line) => sum + line.totalTva);
    double totalTtc() => totalHt() + totalTva();

    Future<void> handleSave() async {
      if (loading.value) return;
      if (!(formKey.currentState?.validate() ?? false)) return;
      if (selectedClientId.value == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Selectionnez un client.')),
        );
        return;
      }

      final orgId = SupabaseService
          .client.auth.currentSession?.user.userMetadata?['org_id'] as String?;
      if (orgId == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Aucune organisation active detectee.')),
        );
        return;
      }

      loading.value = true;
      try {
        final payload = {
          'doc_type': docType,
          'status': status.value,
          'client_id': selectedClientId.value,
          'issued_at': (issuedAt.value ?? DateTime.now()).toIso8601String(),
          'due_at': dueAt.value?.toIso8601String(),
          'currency': 'EUR',
          'total_ht': totalHt(),
          'total_tva': totalTva(),
          'total_ttc': totalTtc(),
          'meta': {
            'conditions': notesController.text.trim(),
          },
        };
        if (numberController.text.trim().isNotEmpty) {
          payload['number'] = numberController.text.trim();
        }

        String documentIdValue = documentId ?? '';

        if (isEditing) {
          await SupabaseService.client
              .from('documents')
              .update(payload)
              .eq('id', documentId!);
          documentIdValue = documentId!;
          await SupabaseService.client
              .from('document_lines')
              .delete()
              .eq('document_id', documentIdValue);
        } else {
          payload['org_id'] = orgId;
          final insert = await SupabaseService.client
              .from('documents')
              .insert(payload)
              .select('id')
              .single();
          final insertData = SupabaseService.dataMap(insert);
          if (insertData == null) {
            throw StateError('Creation du document impossible (id manquant)');
          }
          documentIdValue = insertData['id'] as String;
        }

        if (linesState.value.isNotEmpty) {
          final linePayload = linesState.value.map((line) {
            return {
              'document_id': documentIdValue,
              'org_id': orgId,
              'description': line.description,
              'qty': line.qty,
              'unit_price_ht': line.unitPrice,
              'tax_rate': line.taxRate,
              'discount_rate': line.discountRate,
              'line_total_ht': line.totalHt,
            };
          }).toList();

          await SupabaseService.client
              .from('document_lines')
              .insert(linePayload);
        }

        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
                content:
                    Text(isEditing ? 'Document mis a jour' : 'Document cree')),
          );
          Navigator.of(context).pop(true);
          ref.invalidate(documentsProvider(DocumentTypeFilter.values
              .firstWhere((value) => value.name == docType)));
          ref.invalidate(dashboardMetricsProvider);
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

    Future<void> pickDate(ValueNotifier<DateTime?> target) async {
      final initial = target.value ?? DateTime.now();
      final picked = await showDatePicker(
        context: context,
        initialDate: initial,
        firstDate: DateTime(initial.year - 5),
        lastDate: DateTime(initial.year + 5),
      );
      if (picked != null) {
        target.value = picked;
      }
    }

    return documentSnapshot.connectionState == ConnectionState.waiting &&
            isEditing
        ? const Center(child: CircularProgressIndicator())
        : Form(
            key: formKey,
            child: ListView(
              padding: const EdgeInsets.all(24),
              children: [
                Row(
                  children: [
                    Expanded(
                      child: clientsAsync.when(
                        data: (clients) => DropdownButtonFormField<String>(
                          initialValue: selectedClientId.value,
                          decoration:
                              const InputDecoration(labelText: 'Client'),
                          items: clients
                              .map(
                                (client) => DropdownMenuItem(
                                  value: client.id,
                                  child: Text(client.displayName.isEmpty
                                      ? client.email
                                      : client.displayName),
                                ),
                              )
                              .toList(),
                          onChanged: (value) => selectedClientId.value = value,
                          validator: (value) =>
                              value == null ? 'Champ requis' : null,
                        ),
                        loading: () => const LinearProgressIndicator(),
                        error: (error, _) => Text('Erreur clients: $error'),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        initialValue: status.value,
                        decoration: const InputDecoration(labelText: 'Statut'),
                        items: (_statusByType[docType] ?? ['draft'])
                            .map((value) => DropdownMenuItem(
                                value: value, child: Text(value.toUpperCase())))
                            .toList(),
                        onChanged: (value) =>
                            status.value = value ?? status.value,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: _DateField(
                        label: 'Date emission',
                        value: issuedAt.value,
                        formatted: issuedAt.value != null
                            ? dateFormatter.format(issuedAt.value!)
                            : '-',
                        onPressed: () => pickDate(issuedAt),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: _DateField(
                        label: docType == 'invoice' ? 'Echeance' : 'Validite',
                        value: dueAt.value,
                        formatted: dueAt.value != null
                            ? dateFormatter.format(dueAt.value!)
                            : '-',
                        onPressed: () => pickDate(dueAt),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: numberController,
                  decoration: InputDecoration(
                    labelText: docType == 'invoice'
                        ? 'Numero (optionnel)'
                        : 'Reference (optionnel)',
                  ),
                ),
                const SizedBox(height: 24),
                Text('Lignes', style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 12),
                ...linesState.value.asMap().entries.map((entry) {
                  final index = entry.key;
                  final line = entry.value;
                  return _LineRow(
                    key: ValueKey('line-$index-${line.hashCode}'),
                    line: line,
                    onChanged: (updated) {
                      final copy = [...linesState.value];
                      copy[index] = updated;
                      linesState.value = copy;
                    },
                    onRemove: linesState.value.length == 1
                        ? null
                        : () {
                            final copy = [...linesState.value];
                            copy.removeAt(index);
                            linesState.value = copy;
                          },
                  );
                }),
                const SizedBox(height: 12),
                Align(
                  alignment: Alignment.centerLeft,
                  child: OutlinedButton.icon(
                    onPressed: () =>
                        linesState.value = [...linesState.value, _LineModel()],
                    icon: const Icon(Icons.add),
                    label: const Text('Ajouter une ligne'),
                  ),
                ),
                const SizedBox(height: 24),
                _TotalsCard(
                  amountFormatter: amountFormatter,
                  totalHt: totalHt(),
                  totalTva: totalTva(),
                  totalTtc: totalTtc(),
                ),
                const SizedBox(height: 24),
                TextFormField(
                  controller: notesController,
                  decoration:
                      const InputDecoration(labelText: 'Conditions / notes'),
                  maxLines: 3,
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
                            child: CircularProgressIndicator(strokeWidth: 2))
                        : const Icon(Icons.save_outlined),
                    label: Text(
                        loading.value ? 'Enregistrement...' : 'Enregistrer'),
                  ),
                ),
              ],
            ),
          );
  }
}

class _LineModel {
  _LineModel({
    this.description = '',
    this.qty = 1,
    this.unitPrice = 0,
    this.taxRate = 20,
    this.discountRate = 0,
  });

  final String description;
  final double qty;
  final double unitPrice;
  final double taxRate;
  final double discountRate;

  double get totalHt {
    final base = qty * unitPrice;
    final discount = base * (discountRate / 100);
    return base - discount;
  }

  double get totalTva => totalHt * (taxRate / 100);

  _LineModel copyWith({
    String? description,
    double? qty,
    double? unitPrice,
    double? taxRate,
    double? discountRate,
  }) {
    return _LineModel(
      description: description ?? this.description,
      qty: qty ?? this.qty,
      unitPrice: unitPrice ?? this.unitPrice,
      taxRate: taxRate ?? this.taxRate,
      discountRate: discountRate ?? this.discountRate,
    );
  }
}

class _LineRow extends HookWidget {
  const _LineRow(
      {super.key,
      required this.line,
      required this.onChanged,
      required this.onRemove});

  final _LineModel line;
  final ValueChanged<_LineModel> onChanged;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    final descriptionController =
        useTextEditingController(text: line.description);
    final qtyController = useTextEditingController(text: line.qty.toString());
    final priceController =
        useTextEditingController(text: line.unitPrice.toString());
    final taxController =
        useTextEditingController(text: line.taxRate.toString());
    final discountController =
        useTextEditingController(text: line.discountRate.toString());

    useEffect(() {
      descriptionController.text = line.description;
      qtyController.text = line.qty.toString();
      priceController.text = line.unitPrice.toString();
      taxController.text = line.taxRate.toString();
      discountController.text = line.discountRate.toString();
      return null;
    }, [line]);

    void notify() {
      final qty =
          double.tryParse(qtyController.text.replaceAll(',', '.')) ?? line.qty;
      final price =
          double.tryParse(priceController.text.replaceAll(',', '.')) ??
              line.unitPrice;
      final tax = double.tryParse(taxController.text.replaceAll(',', '.')) ??
          line.taxRate;
      final discount =
          double.tryParse(discountController.text.replaceAll(',', '.')) ??
              line.discountRate;
      onChanged(line.copyWith(
        description: descriptionController.text,
        qty: qty,
        unitPrice: price,
        taxRate: tax,
        discountRate: discount,
      ));
    }

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 0,
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: Theme.of(context).dividerColor)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: descriptionController,
                    decoration: const InputDecoration(labelText: 'Description'),
                    onChanged: (_) => notify(),
                  ),
                ),
                if (onRemove != null)
                  IconButton(
                    tooltip: 'Supprimer',
                    onPressed: onRemove,
                    icon: const Icon(Icons.delete_outline),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: qtyController,
                    decoration: const InputDecoration(labelText: 'Quantite'),
                    keyboardType: TextInputType.number,
                    onChanged: (_) => notify(),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextField(
                    controller: priceController,
                    decoration: const InputDecoration(labelText: 'Prix HT'),
                    keyboardType: TextInputType.number,
                    onChanged: (_) => notify(),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: taxController,
                    decoration: const InputDecoration(labelText: 'TVA (%)'),
                    keyboardType: TextInputType.number,
                    onChanged: (_) => notify(),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextField(
                    controller: discountController,
                    decoration: const InputDecoration(labelText: 'Remise (%)'),
                    keyboardType: TextInputType.number,
                    onChanged: (_) => notify(),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _TotalsCard extends StatelessWidget {
  const _TotalsCard({
    required this.amountFormatter,
    required this.totalHt,
    required this.totalTva,
    required this.totalTtc,
  });

  final NumberFormat amountFormatter;
  final double totalHt;
  final double totalTva;
  final double totalTtc;

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            _TotalRow(
                label: 'Total HT', value: amountFormatter.format(totalHt)),
            const SizedBox(height: 8),
            _TotalRow(label: 'TVA', value: amountFormatter.format(totalTva)),
            const Divider(height: 24),
            _TotalRow(
                label: 'Total TTC',
                value: amountFormatter.format(totalTtc),
                emphasize: true),
          ],
        ),
      ),
    );
  }
}

class _TotalRow extends StatelessWidget {
  const _TotalRow(
      {required this.label, required this.value, this.emphasize = false});

  final String label;
  final String value;
  final bool emphasize;

  @override
  Widget build(BuildContext context) {
    final style = emphasize
        ? Theme.of(context)
            .textTheme
            .titleMedium
            ?.copyWith(fontWeight: FontWeight.bold)
        : Theme.of(context).textTheme.bodyMedium;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: style),
        Text(value, style: style),
      ],
    );
  }
}

class _DateField extends StatelessWidget {
  const _DateField(
      {required this.label,
      required this.value,
      required this.formatted,
      required this.onPressed});

  final String label;
  final DateTime? value;
  final String formatted;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return InputDecorator(
      decoration: InputDecoration(
          labelText: label,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12))),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(formatted),
          IconButton(
            tooltip: 'Choisir une date',
            onPressed: onPressed,
            icon: const Icon(Icons.calendar_month_outlined),
          ),
        ],
      ),
    );
  }
}
