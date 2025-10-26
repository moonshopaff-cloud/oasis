import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:oasis/services/supabase_service.dart';

final changelogProvider = FutureProvider<List<ChangelogEntry>>((ref) async {
  if (SupabaseService.isSimulated) {
    return const [
      ChangelogEntry(
        id: 'simulated-1',
        title: 'Activation du pack freemium',
        body:
            'Votre espace Oasis est preconfigure avec les modules essentiels.',
        publishedAt: null,
        isPinned: true,
      ),
      ChangelogEntry(
        id: 'simulated-2',
        title: 'Nouvelle IA locale',
        body: 'Testez les automatisations depuis le menu Assistant IA.',
        publishedAt: null,
        isPinned: false,
      ),
    ];
  }

  final client = SupabaseService.clientOrNull;
  if (client == null) return const [];

  final response = await client
      .from('changelog')
      .select('id, title, body, published_at, is_pinned')
      .order('published_at', ascending: false)
      .limit(100);

  return SupabaseService.dataList(response)
      .map(ChangelogEntry.fromJson)
      .toList();
});

class ChangelogEntry {
  const ChangelogEntry({
    required this.id,
    required this.title,
    required this.body,
    required this.publishedAt,
    required this.isPinned,
  });

  factory ChangelogEntry.fromJson(Map<String, dynamic> json) {
    return ChangelogEntry(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? '',
      body: json['body'] as String? ?? '',
      publishedAt: DateTime.tryParse(json['published_at'] as String? ?? ''),
      isPinned: json['is_pinned'] as bool? ?? false,
    );
  }

  final String id;
  final String title;
  final String body;
  final DateTime? publishedAt;
  final bool isPinned;
}
