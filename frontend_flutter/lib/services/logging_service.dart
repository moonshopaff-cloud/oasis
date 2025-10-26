import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:oasis/app_config.dart';
import 'package:oasis/services/supabase_service.dart';

/// Service for sending logs to Supabase Edge Function
class LoggingService {
  LoggingService._();

  static const String _logEventFunctionUrl =
      '${AppConfig.supabaseUrl}/functions/v1/log_event';

  /// Send log to Supabase Edge Function
  static Future<void> sendLog(Map<String, dynamic> logEntry) async {
    try {
      final client = SupabaseService.client;
      final session = client.auth.currentSession;

      // Prepare payload
      final payload = {
        'level': logEntry['level'],
        'message': logEntry['message'],
        'platform': logEntry['platform'],
        'environment': logEntry['environment'],
        if (logEntry.containsKey('error')) 'error': logEntry['error'],
        if (logEntry.containsKey('stackTrace'))
          'stackTrace': logEntry['stackTrace'],
        if (logEntry.containsKey('context')) 'context': logEntry['context'],
        // Add user and org context if available
        if (session?.user.id != null) 'userId': session!.user.id,
      };

      // Get org_id if available (from user metadata or local storage)
      final orgId = session?.user.userMetadata?['org_id'];
      if (orgId != null) {
        payload['orgId'] = orgId;
      }

      // Send to Edge Function
      final response = await http.post(
        Uri.parse(_logEventFunctionUrl),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer ${AppConfig.supabaseAnonKey}',
        },
        body: jsonEncode(payload),
      );

      if (response.statusCode != 201) {
        // Log failure but don't throw - we don't want logging errors to break the app
        print(
            '[LoggingService] Failed to send log: ${response.statusCode} ${response.body}');
      }
    } catch (e) {
      // Silently fail - logging should never break the app
      print('[LoggingService] Error sending log: $e');
    }
  }

  /// Batch send multiple logs (for performance)
  static Future<void> sendLogBatch(List<Map<String, dynamic>> logEntries) async {
    // For now, send them individually
    // In the future, create a batch endpoint in the Edge Function
    for (final entry in logEntries) {
      await sendLog(entry);
    }
  }
}
