import 'package:flutter/foundation.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:oasis/providers/auth_provider.dart';
import 'package:oasis/services/audit_service.dart';
import 'package:oasis/services/supabase_service.dart';

class ConsentRecord {
  const ConsentRecord({
    required this.acceptedTerms,
    required this.acceptedPrivacy,
    required this.marketing,
    required this.aiAutomation,
    this.ipAddress,
    this.consentedAt,
  });

  final bool acceptedTerms;
  final bool acceptedPrivacy;
  final bool marketing;
  final bool aiAutomation;
  final String? ipAddress;
  final DateTime? consentedAt;

  bool get isComplete => acceptedTerms && acceptedPrivacy;

  ConsentRecord copyWith({
    bool? acceptedTerms,
    bool? acceptedPrivacy,
    bool? marketing,
    bool? aiAutomation,
    String? ipAddress,
    DateTime? consentedAt,
  }) {
    return ConsentRecord(
      acceptedTerms: acceptedTerms ?? this.acceptedTerms,
      acceptedPrivacy: acceptedPrivacy ?? this.acceptedPrivacy,
      marketing: marketing ?? this.marketing,
      aiAutomation: aiAutomation ?? this.aiAutomation,
      ipAddress: ipAddress ?? this.ipAddress,
      consentedAt: consentedAt ?? this.consentedAt,
    );
  }
}

final _simulatedConsentProvider =
    StateProvider.family<ConsentRecord?, String>((ref, userId) => null);

final consentProvider = FutureProvider<ConsentRecord?>((ref) async {
  final auth = ref.watch(authControllerProvider);
  if (auth == null) {
    debugPrint('[consentProvider] auth is null');
    return null;
  }

  debugPrint(
      '[consentProvider] auth loaded: userId=${auth.userId}, orgId=${auth.orgId}');

  if (SupabaseService.isSimulated) {
    debugPrint('[consentProvider] Using simulated mode');
    return ref.watch(_simulatedConsentProvider(auth.userId));
  }

  final client = SupabaseService.clientOrNull;
  if (client == null) {
    debugPrint('[consentProvider] client is null');
    return null;
  }

  if (auth.orgId == null) {
    debugPrint('[consentProvider] ERROR: orgId is null! Cannot load consent.');
    return null;
  }

  debugPrint(
      '[consentProvider] Querying user_consents for orgId=${auth.orgId}, userId=${auth.userId}');

  final response = await client
      .from('user_consents')
      .select(
        'accepted_terms, accepted_privacy, consent_marketing, consent_ai, consent_rgpd, ip_address, consented_at',
      )
      .eq('org_id', auth.orgId!)
      .eq('user_id', auth.userId)
      .maybeSingle();

  if (response == null) {
    debugPrint('[consentProvider] No consent record found');
    return null;
  }

  debugPrint(
      '[consentProvider] Consent record found: accepted_terms=${response['accepted_terms']}, accepted_privacy=${response['accepted_privacy']}');

  return ConsentRecord(
    acceptedTerms: (response['accepted_terms'] as bool?) ??
        (response['consent_rgpd'] as bool?) ??
        false,
    acceptedPrivacy: (response['accepted_privacy'] as bool?) ??
        (response['consent_rgpd'] as bool?) ??
        false,
    marketing: (response['consent_marketing'] as bool?) ?? false,
    aiAutomation: (response['consent_ai'] as bool?) ?? false,
    ipAddress: response['ip_address'] as String?,
    consentedAt: response['consented_at'] == null
        ? null
        : DateTime.tryParse(response['consented_at'] as String),
  );
});

class ConsentController {
  ConsentController(this._ref);

  final Ref _ref;

  Future<void> accept({
    required bool acceptedTerms,
    required bool acceptedPrivacy,
    bool marketing = false,
    bool ai = true,
    String? ipAddress,
  }) async {
    final auth = _ref.read(authControllerProvider);
    if (auth == null) {
      debugPrint('[ConsentController] accept: auth is null');
      return;
    }

    debugPrint(
        '[ConsentController] accept called: orgId=${auth.orgId}, userId=${auth.userId}');

    if (!acceptedTerms || !acceptedPrivacy) {
      throw StateError(
          'Les conditions et la politique doivent etre acceptees.');
    }

    if (SupabaseService.isSimulated) {
      debugPrint('[ConsentController] Using simulated mode');
      _ref.read(_simulatedConsentProvider(auth.userId).notifier).state =
          ConsentRecord(
        acceptedTerms: acceptedTerms,
        acceptedPrivacy: acceptedPrivacy,
        marketing: marketing,
        aiAutomation: ai,
        ipAddress: ipAddress,
        consentedAt: DateTime.now(),
      );
      return;
    }

    final client = SupabaseService.clientOrNull;
    if (client == null) {
      debugPrint('[ConsentController] accept: client is null');
      return;
    }

    if (auth.orgId == null) {
      debugPrint(
          '[ConsentController] ERROR: orgId is null! Cannot save consent.');
      return;
    }

    debugPrint('[ConsentController] Upserting consent to user_consents...');

    await client.from('user_consents').upsert(
      {
        'org_id': auth.orgId!,
        'user_id': auth.userId,
        'accepted_terms': acceptedTerms,
        'accepted_privacy': acceptedPrivacy,
        'consent_marketing': marketing,
        'consent_rgpd': acceptedTerms && acceptedPrivacy,
        'consent_ai': ai,
        'ip_address': ipAddress,
        'updated_at': DateTime.now().toIso8601String(),
      },
      onConflict: 'user_id,org_id',
    );

    debugPrint('[ConsentController] Consent upserted successfully');

    await AuditService.log(
      action: 'consent.accepted',
      entity: 'user',
      entityId: auth.userId,
      details: {
        'accepted_terms': acceptedTerms,
        'accepted_privacy': acceptedPrivacy,
        'marketing': marketing,
        'ai': ai,
      },
      orgId: auth.orgId,
    );

    debugPrint('[ConsentController] Invalidating consentProvider...');
    _ref.invalidate(consentProvider);
    debugPrint('[ConsentController] Consent acceptance complete');
  }

  Future<void> refuse({String? reason}) async {
    final auth = _ref.read(authControllerProvider);
    if (auth == null) return;

    if (SupabaseService.isSimulated) {
      _ref.read(_simulatedConsentProvider(auth.userId).notifier).state = null;
      return;
    }

    final client = SupabaseService.clientOrNull;
    if (client == null || auth.orgId == null) return;

    await client
        .from('user_consents')
        .delete()
        .eq('org_id', auth.orgId!)
        .eq('user_id', auth.userId);

    await AuditService.log(
      action: 'consent.refused',
      entity: 'user',
      entityId: auth.userId,
      details: {'reason': reason},
      orgId: auth.orgId,
    );

    _ref.invalidate(consentProvider);
  }
}

final consentControllerProvider = Provider<ConsentController>((ref) {
  return ConsentController(ref);
});
