import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:oasis/providers/auth_provider.dart';
import 'package:oasis/services/supabase_service.dart';

final membersProvider = FutureProvider<List<MemberInfo>>((ref) async {
  final auth = ref.watch(authControllerProvider);
  if (auth == null) return const [];

  if (SupabaseService.isSimulated) {
    return const [
      MemberInfo(
          userId: 'simulated-owner',
          email: 'owner@oasis.test',
          role: 'owner',
          status: 'active'),
      MemberInfo(
          userId: 'simulated-staff',
          email: 'staff@oasis.test',
          role: 'staff',
          status: 'active'),
    ];
  }

  final client = SupabaseService.clientOrNull;
  if (client == null || auth.orgId == null) return const [];

  final response = await client
      .from('org_members')
      .select('user_id, role, status')
      .eq('org_id', auth.orgId!)
      .order('created_at', ascending: true);

  return SupabaseService.dataList(response).map(MemberInfo.fromJson).toList();
});

class MemberInfo {
  const MemberInfo({
    required this.userId,
    required this.email,
    required this.role,
    required this.status,
  });

  final String userId;
  final String email;
  final String role;
  final String status;

  factory MemberInfo.fromJson(Map<String, dynamic> json) {
    return MemberInfo(
      userId: json['user_id'] as String,
      email: '${json['user_id']}@oasis.local',
      role: json['role'] as String? ?? 'member',
      status: json['status'] as String? ?? 'active',
    );
  }
}
