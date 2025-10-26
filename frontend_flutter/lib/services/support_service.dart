import 'package:oasis/services/supabase_service.dart';

class SupportService {
  SupportService._();

  static Future<void> submitTicket({
    required String kind,
    required String message,
    String? email,
  }) async {
    if (SupabaseService.isSimulated) {
      return;
    }
    final client = SupabaseService.clientOrNull;
    if (client == null) {
      throw StateError('Supabase non initialisé');
    }

    await client.functions.invoke(
      'support_ticket',
      body: {
        'type': kind,
        'message': message,
        if (email != null && email.isNotEmpty) 'email': email,
      },
    );
  }
}
