import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:oasis/providers/export_provider.dart';

class ExportsPage extends HookConsumerWidget {
  const ExportsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final controller = ref.read(exportControllerProvider);
    final isProcessing = ValueNotifier<String?>(null);

    Future<void> run(String entity) async {
      if (isProcessing.value != null) return;
      isProcessing.value = entity;
      final message = await controller.exportCsv(entity);
      isProcessing.value = null;
      if (context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(message)));
      }
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Exports CSV')),
      body: ValueListenableBuilder<String?>(
        valueListenable: isProcessing,
        builder: (context, current, _) {
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _ExportTile(
                  label: 'Clients',
                  disabled: current != null,
                  onPressed: () => run('clients')),
              _ExportTile(
                  label: 'Produits',
                  disabled: current != null,
                  onPressed: () => run('products')),
              _ExportTile(
                  label: 'Documents',
                  disabled: current != null,
                  onPressed: () => run('documents')),
            ],
          );
        },
      ),
    );
  }
}

class _ExportTile extends StatelessWidget {
  const _ExportTile(
      {required this.label, required this.disabled, required this.onPressed});

  final String label;
  final bool disabled;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        title: Text(label),
        trailing: FilledButton(
          onPressed: disabled ? null : onPressed,
          child: const Text('Exporter'),
        ),
      ),
    );
  }
}
