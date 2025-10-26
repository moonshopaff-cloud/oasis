import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:oasis/providers/status_provider.dart';

class StatusPage extends ConsumerWidget {
  const StatusPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bannersAsync = ref.watch(statusBannerProvider);

    Future<void> refresh() {
      return ref.refresh(statusBannerProvider.future);
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Statut & incidents'),
        actions: [
          IconButton(
            tooltip: 'Actualiser',
            onPressed: () {
              ref.invalidate(statusBannerProvider);
            },
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: bannersAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => _ErrorView(
          message: 'Chargement impossible: $error',
          onRetry: refresh,
        ),
        data: (banners) {
          if (banners.isEmpty) {
            return const _EmptyView(
              message: 'Aucune alerte en cours. Tout fonctionne normalement.',
            );
          }
          return RefreshIndicator(
            onRefresh: refresh,
            child: ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: banners.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final banner = banners[index];
                final color = _levelColor(context, banner.level);
                final icon = _levelIcon(banner.level);
                return Card(
                  child: ListTile(
                    leading: Icon(icon, color: color),
                    title: Text(
                      banner.message,
                      style: Theme.of(context).textTheme.bodyLarge,
                    ),
                    subtitle: banner.createdAt == null
                        ? null
                        : Text(_formatDateTime(banner.createdAt!)),
                    trailing: Text(
                      _labelForLevel(banner.level),
                      style: Theme.of(context)
                          .textTheme
                          .labelMedium
                          ?.copyWith(color: color),
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}

Color _levelColor(BuildContext context, StatusLevel level) {
  final colors = Theme.of(context).colorScheme;
  return switch (level) {
    StatusLevel.warning => colors.tertiary,
    StatusLevel.incident => colors.error,
    StatusLevel.info => colors.primary,
  };
}

IconData _levelIcon(StatusLevel level) {
  return switch (level) {
    StatusLevel.warning => Icons.warning_amber_outlined,
    StatusLevel.incident => Icons.report_gmailerrorred_outlined,
    StatusLevel.info => Icons.info_outline,
  };
}

String _labelForLevel(StatusLevel level) {
  return switch (level) {
    StatusLevel.warning => 'Attention',
    StatusLevel.incident => 'Incident',
    StatusLevel.info => 'Info',
  };
}

String _formatDateTime(DateTime dateTime) {
  return '${dateTime.day.toString().padLeft(2, '0')}/${dateTime.month.toString().padLeft(2, '0')} '
      '${dateTime.hour.toString().padLeft(2, '0')}:${dateTime.minute.toString().padLeft(2, '0')}';
}

class _EmptyView extends StatelessWidget {
  const _EmptyView({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.shield_outlined, size: 48),
            const SizedBox(height: 16),
            Text(
              message,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  const _ErrorView({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, size: 48),
            const SizedBox(height: 12),
            Text(
              message,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: const Text('Réessayer'),
            ),
          ],
        ),
      ),
    );
  }
}
