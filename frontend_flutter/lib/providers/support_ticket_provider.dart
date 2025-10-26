import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:oasis/services/support_service.dart';

class SupportTicketController {
  const SupportTicketController();

  Future<void> submit({
    required String kind,
    required String message,
    String? email,
  }) async {
    await SupportService.submitTicket(
      kind: kind,
      message: message,
      email: email,
    );
  }
}

final supportTicketControllerProvider =
    Provider<SupportTicketController>((ref) {
  return const SupportTicketController();
});
