import 'package:flutter/foundation.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:oasis/providers/auth_provider.dart';
import 'package:oasis/providers/modules_provider.dart';
import 'package:oasis/services/supabase_service.dart';

class MarketplaceController {
  MarketplaceController(this._ref);

  final Ref _ref;

  Future<String?> createCheckout(ModuleSummary module) async {
    final auth = _ref.read(authControllerProvider);
    if (auth == null) {
      debugPrint('[MarketplaceController] createCheckout: auth is null');
      return null;
    }

    debugPrint(
        '[MarketplaceController] createCheckout for ${module.code}, orgId=${auth.orgId}');

    if (SupabaseService.isSimulated) {
      debugPrint('[MarketplaceController] Using simulated checkout');
      return 'https://checkout.simulated/${module.code}';
    }

    final client = SupabaseService.clientOrNull;
    if (client == null) {
      debugPrint('[MarketplaceController] createCheckout: client is null');
      return null;
    }

    if (auth.orgId == null) {
      debugPrint(
          '[MarketplaceController] ERROR: orgId is null! Cannot create checkout.');
      return null;
    }

    debugPrint('[MarketplaceController] Calling create_checkout_session...');

    final response =
        await client.functions.invoke('create_checkout_session', body: {
      'orgId': auth.orgId,
      'moduleCode': module.code,
      'successUrl': 'https://example.com/success',
      'cancelUrl': 'https://example.com/cancel',
    });

    debugPrint(
        '[MarketplaceController] create_checkout_session response: ${response.data}');

    final data = response.data as Map<String, dynamic>?;
    final url = data?['data']?['url'] as String?;
    debugPrint('[MarketplaceController] Checkout URL: $url');
    return url;
  }

  Future<void> toggleModule(ModuleSummary module,
      {required bool enable}) async {
    final auth = _ref.read(authControllerProvider);
    if (auth == null) {
      debugPrint('[MarketplaceController] toggleModule: auth is null');
      return;
    }

    debugPrint(
        '[MarketplaceController] toggleModule: ${module.code}, enable=$enable, orgId=${auth.orgId}');

    if (SupabaseService.isSimulated) {
      debugPrint(
          '[MarketplaceController] Simulated mode, invalidating modulesProvider');
      _ref.invalidate(modulesProvider);
      return;
    }

    final client = SupabaseService.clientOrNull;
    if (client == null) {
      debugPrint('[MarketplaceController] toggleModule: client is null');
      return;
    }

    if (auth.orgId == null) {
      debugPrint(
          '[MarketplaceController] ERROR: orgId is null! Cannot toggle module.');
      return;
    }

    await client.functions.invoke('marketplace_activate', body: {
      'orgId': auth.orgId,
      'moduleCode': module.code,
      'action': enable ? 'activate' : 'deactivate',
    });
    _ref.invalidate(modulesProvider);
  }
}

final marketplaceControllerProvider = Provider<MarketplaceController>((ref) {
  return MarketplaceController(ref);
});
