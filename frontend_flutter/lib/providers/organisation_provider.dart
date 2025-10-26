import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:oasis/providers/auth_provider.dart';
import 'package:oasis/services/supabase_service.dart';

final organisationProvider = FutureProvider<OrganisationInfo>((ref) async {
  final auth = ref.watch(authControllerProvider);
  if (auth == null) return OrganisationInfo.empty();

  if (SupabaseService.isSimulated) {
    return OrganisationInfo(
      id: 'simulated-org',
      name: 'Oasis Demo',
      address: '1 rue de la Simulation, 75000 Paris',
      plan: 'free',
      currency: 'EUR',
      quotas: const QuotaInfo(
          users: 3,
          products: 50,
          clients: 100,
          documents: 100,
          storageMb: 1024),
    );
  }

  final client = SupabaseService.clientOrNull;
  if (client == null || auth.orgId == null) return OrganisationInfo.empty();

  final response = await client
      .from('organisations')
      .select(
          'id, name, address, plan, currency, quota_users, quota_products, quota_clients, quota_documents, quota_storage_mb')
      .eq('id', auth.orgId!)
      .maybeSingle();

  final data = SupabaseService.dataMap(response);
  if (data == null) return OrganisationInfo.empty();

  final address = data['address'];
  return OrganisationInfo(
    id: data['id'] as String,
    name: data['name'] as String? ?? 'Organisation',
    address: address is Map<String, dynamic>
        ? address['line1'] as String? ?? ''
        : address as String? ?? '',
    plan: data['plan'] as String? ?? 'free',
    currency: data['currency'] as String? ?? 'EUR',
    quotas: QuotaInfo(
      users: data['quota_users'] as int? ?? 0,
      products: data['quota_products'] as int? ?? 0,
      clients: data['quota_clients'] as int? ?? 0,
      documents: data['quota_documents'] as int? ?? 0,
      storageMb: data['quota_storage_mb'] as int? ?? 0,
    ),
  );
});

class OrganisationInfo {
  OrganisationInfo({
    required this.id,
    required this.name,
    required this.address,
    required this.plan,
    required this.currency,
    required this.quotas,
  });

  final String id;
  final String name;
  final String address;
  final String plan;
  final String currency;
  final QuotaInfo quotas;

  factory OrganisationInfo.empty() => OrganisationInfo(
        id: 'unknown',
        name: 'Organisation',
        address: '',
        plan: 'free',
        currency: 'EUR',
        quotas: const QuotaInfo(
            users: 0, products: 0, clients: 0, documents: 0, storageMb: 0),
      );
}

class QuotaInfo {
  const QuotaInfo({
    required this.users,
    required this.products,
    required this.clients,
    required this.documents,
    required this.storageMb,
  });

  final int users;
  final int products;
  final int clients;
  final int documents;
  final int storageMb;
}
