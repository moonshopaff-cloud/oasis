import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:oasis/providers/auth_provider.dart';
import 'package:oasis/services/supabase_service.dart';

final clientsProvider =
    FutureProvider.autoDispose<List<ClientSummary>>((ref) async {
  final auth = ref.watch(authControllerProvider);
  if (auth == null) return const [];

  if (SupabaseService.isSimulated) {
    return const [
      ClientSummary(
          id: 'client-1',
          displayName: 'ACME Corp',
          email: 'contact@acme.test',
          type: 'b2b'),
      ClientSummary(
          id: 'client-2',
          displayName: 'Jane Doe',
          email: 'jane@example.com',
          type: 'b2c'),
    ];
  }

  final client = SupabaseService.clientOrNull;
  if (client == null || auth.orgId == null) return const [];

  final response = await client
      .from('clients')
      .select('id, company, first_name, last_name, email, type')
      .eq('org_id', auth.orgId!)
      .order('created_at', ascending: false);

  return SupabaseService.dataList(response)
      .map(ClientSummary.fromJson)
      .toList();
});

class ClientSummary {
  const ClientSummary({
    required this.id,
    required this.displayName,
    required this.email,
    required this.type,
  });

  final String id;
  final String displayName;
  final String email;
  final String type;

  factory ClientSummary.fromJson(Map<String, dynamic> json) {
    final company = json['company'] as String?;
    final firstName = json['first_name'] as String? ?? '';
    final lastName = json['last_name'] as String? ?? '';
    final composed =
        [firstName, lastName].where((part) => part.isNotEmpty).join(' ').trim();

    return ClientSummary(
      id: json['id'] as String,
      displayName: (company?.isNotEmpty ?? false)
          ? company!
          : (composed.isNotEmpty ? composed : 'Client'),
      email: json['email'] as String? ?? '',
      type: json['type'] as String? ?? 'b2b',
    );
  }
}
