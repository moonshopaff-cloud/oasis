import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:oasis/services/supabase_service.dart';

final consentBannerVisibleProvider = StateProvider<bool>((ref) => true);

class ConsentBanner extends ConsumerWidget {
  const ConsentBanner({super.key});

  Future<void> _acceptAll(WidgetRef ref) async {
    try {
      final client = SupabaseService.client;
      final user = client.auth.currentUser;
      if (user == null) return;

      final consentTypes = [
        'cookies_functional',
        'cookies_analytics',
        'cookies_marketing',
      ];

      for (final type in consentTypes) {
        await client.functions.invoke('update_consent', body: {
          'consentType': type,
          'given': true,
          'version': '1.0',
        });
      }

      ref.read(consentBannerVisibleProvider.notifier).state = false;
    } catch (e) {
      debugPrint('Error accepting consents: \$e');
    }
  }

  Future<void> _rejectAll(WidgetRef ref) async {
    try {
      final client = SupabaseService.client;
      final user = client.auth.currentUser;
      if (user == null) return;

      await client.functions.invoke('update_consent', body: {
        'consentType': 'cookies_functional',
        'given': true,
        'version': '1.0',
      });

      ref.read(consentBannerVisibleProvider.notifier).state = false;
    } catch (e) {
      debugPrint('Error rejecting consents: \$e');
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isVisible = ref.watch(consentBannerVisibleProvider);

    if (!isVisible) return const SizedBox.shrink();

    return Positioned(
      bottom: 0,
      left: 0,
      right: 0,
      child: Container(
        padding: const EdgeInsets.all(16),
        color: Colors.grey[900],
        child: SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'We use cookies',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'We use cookies to improve your experience, analyze traffic, and personalize content. You can manage your preferences below.',
                style: TextStyle(color: Colors.white70, fontSize: 14),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () => _rejectAll(ref),
                    child: const Text(
                      'Reject All',
                      style: TextStyle(color: Colors.white70),
                    ),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton(
                    onPressed: () => _acceptAll(ref),
                    child: const Text('Accept All'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
