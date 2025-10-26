import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:oasis/services/supabase_service.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class AppAuth {
  const AppAuth({
    required this.userId,
    required this.email,
    required this.emailVerified,
    this.orgId,
    this.role,
  });

  final String userId;
  final String email;
  final bool emailVerified;
  final String? orgId;
  final String? role;
}

String? _verifyEmailRedirect() {
  if (!kIsWeb) return null;
  final base = Uri.base;
  final withoutFragment = base.removeFragment();
  final buffer = StringBuffer(withoutFragment.origin);

  final path = withoutFragment.path;
  if (path.isNotEmpty && path != '/') {
    buffer.write(path);
    if (!path.endsWith('/')) {
      buffer.write('/');
    }
  } else {
    buffer.write('/');
  }

  final usesHash = base.toString().contains('#/');
  if (usesHash) {
    buffer.write('#/verify-email');
  } else {
    buffer.write('verify-email');
  }

  return buffer.toString();
}

class AuthController extends StateNotifier<AppAuth?> {
  AuthController() : super(null) {
    if (!SupabaseService.isSimulated) {
      final client = SupabaseService.clientOrNull;
      if (client != null) {
        final session = client.auth.currentSession;
        if (session != null) {
          _loadFromSession(client, session);
        }
        _subscription = client.auth.onAuthStateChange.listen((stateChange) {
          final session = stateChange.session;
          if (session == null) {
            state = null;
          } else {
            _loadFromSession(client, session);
          }
        });
      }
    }
  }
  StreamSubscription<AuthState>? _subscription;

  bool get isSignedIn => state != null;

  Future<void> refreshSession() async {
    if (SupabaseService.isSimulated) return;
    final client = SupabaseService.clientOrNull;
    final session = client?.auth.currentSession;
    if (client != null && session != null) {
      await _loadFromSession(client, session);
    }
  }

  Future<void> signIn(String email, String password) async {
    if (SupabaseService.isSimulated) {
      state = AppAuth(
        userId: 'simulated-user',
        email: email,
        emailVerified: true,
        orgId: 'simulated-org',
        role: 'owner',
      );
      return;
    }
    final client = SupabaseService.clientOrNull;
    if (client == null) {
      throw StateError('Supabase non initialise');
    }
    final response =
        await client.auth.signInWithPassword(email: email, password: password);
    if (response.session != null) {
      await _loadFromSession(client, response.session!);
    }
  }

  Future<void> register(String email, String password,
      {String? fullName}) async {
    if (SupabaseService.isSimulated) {
      state = AppAuth(
        userId: 'simulated-user',
        email: email,
        emailVerified: true,
        orgId: 'simulated-org',
        role: 'owner',
      );
      return;
    }
    final client = SupabaseService.clientOrNull;
    if (client == null) {
      throw StateError('Supabase non initialise');
    }
    final redirectTo = _verifyEmailRedirect();
    await client.auth.signUp(
      email: email,
      password: password,
      data: {
        if (fullName != null && fullName.isNotEmpty) 'full_name': fullName,
      },
      emailRedirectTo: redirectTo,
    );
  }

  Future<void> resetPassword(String email) async {
    if (SupabaseService.isSimulated) {
      return;
    }
    final client = SupabaseService.clientOrNull;
    if (client == null) return;
    await client.auth.resetPasswordForEmail(email);
  }

  Future<void> resendEmail(String email) async {
    if (SupabaseService.isSimulated) return;
    final client = SupabaseService.clientOrNull;
    if (client == null) return;
    final redirectTo = _verifyEmailRedirect();
    await client.auth.resend(
        type: OtpType.signup, email: email, emailRedirectTo: redirectTo);
  }

  Future<void> signOut() async {
    if (SupabaseService.isSimulated) {
      state = null;
      return;
    }
    final client = SupabaseService.clientOrNull;
    if (client == null) return;
    await client.auth.signOut();
    state = null;
  }

  Future<void> _loadFromSession(SupabaseClient client, Session session) async {
    final user = session.user;
    String? orgId;
    String? role;

    // Use Edge Function with service_role to bypass RLS
    try {
      debugPrint('[AuthController] Calling get_user_org for ${user.id}...');
      final response = await client.functions.invoke(
        'get_user_org',
        body: {'userId': user.id},
      );

      debugPrint('[AuthController] get_user_org response: ${response.data}');

      final data = response.data as Map<String, dynamic>?;
      if (data?['status'] == 'ok') {
        final orgData = data?['data'] as Map<String, dynamic>?;
        orgId = orgData?['orgId'] as String?;
        role = orgData?['role'] as String?;
        debugPrint('[AuthController] Loaded orgId=$orgId, role=$role');
      } else {
        debugPrint('[AuthController] get_user_org returned non-ok status');
      }
    } catch (e) {
      debugPrint('[AuthController] Error calling get_user_org: $e');
      // Fallback to direct query (will fail with RLS but worth trying)
      try {
        final response = await client
            .from('org_members')
            .select('org_id, role')
            .eq('user_id', user.id)
            .eq('status', 'active')
            .maybeSingle();
        if (response != null) {
          orgId = response['org_id'] as String?;
          role = response['role'] as String?;
          debugPrint('[AuthController] Fallback query succeeded: orgId=$orgId');
        }
      } catch (e2) {
        debugPrint('[AuthController] Fallback query also failed: $e2');
      }
    }

    if (!SupabaseService.isSimulated && orgId == null) {
      debugPrint(
        '[AuthController] Aucun rattachement d\'organisation actif pour ${user.id}.',
      );
    }

    final resolvedOrgId =
        orgId ?? (SupabaseService.isSimulated ? 'simulated-org' : null);

    state = AppAuth(
      userId: user.id,
      email: user.email ?? 'unknown@oasis',
      emailVerified: user.emailConfirmedAt != null,
      orgId: resolvedOrgId,
      role: role,
    );

    debugPrint(
        '[AuthController] Final auth state: userId=${user.id}, orgId=$resolvedOrgId, role=$role');
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}

final authControllerProvider =
    StateNotifierProvider<AuthController, AppAuth?>((ref) {
  return AuthController();
});
