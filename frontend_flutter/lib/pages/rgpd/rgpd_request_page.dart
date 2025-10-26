import 'package:flutter/services.dart';
import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:oasis/providers/rgpd_provider.dart';

class RgpdRequestPage extends HookConsumerWidget {
  const RgpdRequestPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final controller = ref.read(rgpdControllerProvider);
    final isProcessing = useState(false);
    final exportPreview = useState<String?>(null);
    final error = useState<String?>(null);

    Future<void> requestExport() async {
      if (isProcessing.value) return;
      isProcessing.value = true;
      try {
        error.value = null;
        final archive = await controller.requestExport();
        if (context.mounted) {
          exportPreview.value = archive;
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
                content: Text(archive == null
                    ? 'Aucune donnee exportee.'
                    : 'Export RGPD genere.')),
          );
        }
      } catch (err) {
        error.value = err.toString();
      } finally {
        isProcessing.value = false;
      }
    }

    Future<void> requestDeletion() async {
      if (isProcessing.value) return;
      isProcessing.value = true;
      try {
        error.value = null;
        await controller.requestDeletion();
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
                content: Text('Demande d\'anonymisation enregistree.')),
          );
        }
        exportPreview.value = null;
      } catch (err) {
        error.value = err.toString();
      } finally {
        isProcessing.value = false;
      }
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Export / Suppression RGPD')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            FilledButton.icon(
              icon: const Icon(Icons.download_outlined),
              onPressed: isProcessing.value ? null : requestExport,
              label: isProcessing.value
                  ? const SizedBox(
                      height: 18,
                      width: 18,
                      child: CircularProgressIndicator(strokeWidth: 2))
                  : const Text('Demander export de mes donnees'),
            ),
            const SizedBox(height: 12),
            FilledButton.tonalIcon(
              icon: const Icon(Icons.delete_forever_outlined),
              onPressed: isProcessing.value ? null : requestDeletion,
              label: const Text('Demander anonymisation'),
            ),
            if (error.value != null) ...[
              const SizedBox(height: 16),
              Text(
                error.value!,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ],
            if (exportPreview.value != null) ...[
              const SizedBox(height: 24),
              Row(
                children: [
                  Text(
                    'Dernier export',
                    style: Theme.of(context)
                        .textTheme
                        .titleMedium
                        ?.copyWith(fontWeight: FontWeight.w600),
                  ),
                  const Spacer(),
                  IconButton(
                    tooltip: 'Copier dans le presse-papiers',
                    onPressed: () => Clipboard.setData(
                        ClipboardData(text: exportPreview.value!)),
                    icon: const Icon(Icons.copy_outlined),
                  ),
                ],
              ),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  color: Theme.of(context)
                      .colorScheme
                      .surfaceContainerHighest
                      .withValues(alpha: 0.4),
                ),
                child: SingleChildScrollView(
                  child: SelectableText(
                    exportPreview.value!,
                    maxLines: 16,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
