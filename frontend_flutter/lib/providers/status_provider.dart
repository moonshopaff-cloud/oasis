import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:oasis/services/supabase_service.dart';

final statusBannerProvider = FutureProvider<List<StatusBanner>>((ref) async {
  if (SupabaseService.isSimulated) {
    return const [
      StatusBanner(
        id: 'simulated-incident',
        message: 'Maintenance planifiee ce soir a 22h.',
        level: StatusLevel.warning,
        active: true,
        createdAt: null,
      ),
      StatusBanner(
        id: 'simulated-info',
        message: 'Nouvelle mise a jour de la marketplace disponible.',
        level: StatusLevel.info,
        active: true,
        createdAt: null,
      ),
    ];
  }

  final client = SupabaseService.clientOrNull;
  if (client == null) return const [];

  final response = await client
      .from('status_banners')
      .select('id, message, level, active, created_at')
      .order('created_at', ascending: false)
      .limit(50);

  return SupabaseService.dataList(response)
      .map(StatusBanner.fromJson)
      .where((banner) => banner.active)
      .toList();
});

class StatusBanner {
  const StatusBanner({
    required this.id,
    required this.message,
    required this.level,
    required this.active,
    required this.createdAt,
  });

  factory StatusBanner.fromJson(Map<String, dynamic> json) {
    return StatusBanner(
      id: json['id'] as String? ?? '',
      message: json['message'] as String? ?? '',
      level: statusLevelFromString(json['level'] as String? ?? 'info'),
      active: json['active'] as bool? ?? true,
      createdAt: DateTime.tryParse(json['created_at'] as String? ?? ''),
    );
  }

  final String id;
  final String message;
  final StatusLevel level;
  final bool active;
  final DateTime? createdAt;
}

enum StatusLevel { info, warning, incident }

StatusLevel statusLevelFromString(String value) {
  switch (value) {
    case 'warning':
      return StatusLevel.warning;
    case 'incident':
      return StatusLevel.incident;
    default:
      return StatusLevel.info;
  }
}
