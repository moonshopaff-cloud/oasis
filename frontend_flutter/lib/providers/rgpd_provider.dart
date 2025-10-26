import 'dart:convert';

import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:oasis/providers/auth_provider.dart';
import 'package:oasis/services/audit_service.dart';
import 'package:oasis/services/supabase_service.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

final rgpdRequestsProvider = FutureProvider<List<RgpdRequest>>((ref) async {
  final auth = ref.watch(authControllerProvider);
  if (auth == null) return const [];

  if (SupabaseService.isSimulated) {
    return [
      RgpdRequest(
        type: 'export',
        status: 'completed',
        createdAt: DateTime.now().subtract(const Duration(days: 1)),
        resultUrl:
            'data:application/json;base64,${base64Encode(utf8.encode('{"simulated":true}'))}',
      ),
    ];
  }

  final client = SupabaseService.clientOrNull;
  if (client == null || auth.orgId == null) return const [];

  final response = await client
      .from('rgpd_requests')
      .select('request_type, status, created_at, result_url')
      .eq('org_id', auth.orgId!)
      .order('created_at', ascending: false);

  return SupabaseService.dataList(response).map(RgpdRequest.fromJson).toList();
});

class RgpdController {
  RgpdController(this._ref);

  final Ref _ref;

  Future<String?> requestExport() async {
    final auth = _ref.read(authControllerProvider);
    if (auth == null) return null;

    if (SupabaseService.isSimulated) {
      final archive = base64Encode(utf8.encode('{"simulation":true}'));
      _ref.invalidate(rgpdRequestsProvider);
      return archive;
    }

    final client = SupabaseService.clientOrNull;
    if (client == null || auth.orgId == null) return null;

    String? requestId;
    try {
      final inserted = await client
          .from('rgpd_requests')
          .insert({
            'org_id': auth.orgId,
            'user_id': auth.userId,
            'request_type': 'export',
            'status': 'processing',
          })
          .select('id')
          .single();
      requestId = inserted['id'] as String?;
    } catch (_) {
      // RLS peut bloquer l'insertion si les métadonnées ne sont pas encore propagées.
    }

    final response = await client.functions
        .invoke('export_user_data', method: HttpMethod.get);

    final data = response.data as Map<String, dynamic>?;
    final payload = data == null ? null : jsonEncode(data);

    if (requestId != null) {
      try {
        await client.from('rgpd_requests').update({
          'status': 'completed',
          'processed_at': DateTime.now().toIso8601String(),
          'result_url': payload,
        }).eq('id', requestId);
      } catch (_) {
        // on ignore l'erreur d'update, le log d'audit couvrira l'action.
      }
    }

    await AuditService.log(
      action: 'rgpd.export_requested',
      entity: 'user',
      entityId: auth.userId,
      details: {'bytes': payload?.length ?? 0},
      orgId: auth.orgId,
    );

    _ref.invalidate(rgpdRequestsProvider);
    return payload;
  }

  Future<void> requestDeletion() async {
    final auth = _ref.read(authControllerProvider);
    if (auth == null) return;

    if (SupabaseService.isSimulated) {
      _ref.invalidate(rgpdRequestsProvider);
      return;
    }

    final client = SupabaseService.clientOrNull;
    if (client == null || auth.orgId == null) return;

    String? requestId;
    try {
      final inserted = await client
          .from('rgpd_requests')
          .insert({
            'org_id': auth.orgId,
            'user_id': auth.userId,
            'request_type': 'erase',
            'status': 'processing',
          })
          .select('id')
          .single();
      requestId = inserted['id'] as String?;
    } catch (_) {
      requestId = null;
    }

    try {
      await client.functions
          .invoke('delete_user_data', method: HttpMethod.post);
      if (requestId != null) {
        await client.from('rgpd_requests').update({
          'status': 'completed',
          'processed_at': DateTime.now().toIso8601String(),
        }).eq('id', requestId);
      }
    } catch (error) {
      if (requestId != null) {
        await client
            .from('rgpd_requests')
            .update({'status': 'failed'}).eq('id', requestId);
      }
      rethrow;
    }

    await AuditService.log(
      action: 'rgpd.deletion_requested',
      entity: 'user',
      entityId: auth.userId,
      orgId: auth.orgId,
    );

    _ref.invalidate(rgpdRequestsProvider);
  }
}

final rgpdControllerProvider = Provider<RgpdController>((ref) {
  return RgpdController(ref);
});

class RgpdRequest {
  const RgpdRequest({
    required this.type,
    required this.status,
    required this.createdAt,
    this.resultUrl,
  });

  final String type;
  final String status;
  final DateTime createdAt;
  final String? resultUrl;

  factory RgpdRequest.fromJson(Map<String, dynamic> json) {
    return RgpdRequest(
      type: json['request_type'] as String? ?? 'export',
      status: json['status'] as String? ?? 'pending',
      createdAt: DateTime.tryParse(json['created_at'] as String? ?? '') ??
          DateTime.now(),
      resultUrl: json['result_url'] as String?,
    );
  }
}
