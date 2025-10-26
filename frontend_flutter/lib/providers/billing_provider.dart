import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:oasis/providers/auth_provider.dart';
import 'package:oasis/services/supabase_service.dart';

final billingProvider = FutureProvider<BillingInfo>((ref) async {
  final auth = ref.watch(authControllerProvider);
  if (auth == null) return const BillingInfo(status: 'inactive');

  if (SupabaseService.isSimulated) {
    return const BillingInfo(
        status: 'simulated',
        customerId: 'cus_demo',
        lastInvoiceUrl: 'https://example.com/invoice');
  }

  final client = SupabaseService.clientOrNull;
  if (client == null || auth.orgId == null) {
    return const BillingInfo(status: 'inactive');
  }

  final response = await client
      .from('billing_links')
      .select(
          'status, stripe_customer_id, stripe_subscription_id, last_invoice_url')
      .eq('org_id', auth.orgId!)
      .maybeSingle();

  final data = SupabaseService.dataMap(response);

  if (data == null) {
    return const BillingInfo(status: 'inactive');
  }

  return BillingInfo(
    status: data['status'] as String? ?? 'inactive',
    customerId: data['stripe_customer_id'] as String?,
    subscriptionId: data['stripe_subscription_id'] as String?,
    lastInvoiceUrl: data['last_invoice_url'] as String?,
  );
});

class BillingInfo {
  const BillingInfo({
    required this.status,
    this.customerId,
    this.subscriptionId,
    this.lastInvoiceUrl,
  });

  final String status;
  final String? customerId;
  final String? subscriptionId;
  final String? lastInvoiceUrl;
}
