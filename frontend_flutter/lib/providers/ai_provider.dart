import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:oasis/providers/auth_provider.dart';
import 'package:oasis/services/supabase_service.dart';

final aiConversationProvider =
    StateNotifierProvider<AiConversationController, List<AiMessage>>((ref) {
  return AiConversationController(ref);
});

class AiConversationController extends StateNotifier<List<AiMessage>> {
  AiConversationController(this._ref)
      : super(const [
          AiMessage(
              role: AiRole.assistant,
              content: 'Bonjour, comment puis-je vous aider ?')
        ]);

  final Ref _ref;

  Future<void> send(String prompt) async {
    if (prompt.trim().isEmpty) return;
    final auth = _ref.read(authControllerProvider);
    if (auth == null) return;

    state = [...state, AiMessage(role: AiRole.user, content: prompt.trim())];

    String reply;
    if (SupabaseService.isSimulated) {
      reply = 'Simulation Ollama reussie';
    } else {
      final client = SupabaseService.clientOrNull;
      if (client == null || auth.orgId == null) {
        reply = 'Le service IA est indisponible.';
      } else {
        try {
          final response = await client.functions.invoke('ai_core', body: {
            'prompt': prompt,
            'model': 'mistral',
            'orgId': auth.orgId,
            'userId': auth.userId,
          });
          final data = response.data as Map<String, dynamic>?;
          reply = data?['data']?['reply'] as String? ?? 'Reponse indisponible.';
        } catch (error) {
          reply = 'Erreur IA: $error';
        }
      }
    }

    state = [
      ...state,
      AiMessage(role: AiRole.assistant, content: reply.trim())
    ];
  }

  void clear() {
    state = const [
      AiMessage(role: AiRole.assistant, content: 'Assistant pret a vous aider.')
    ];
  }
}

enum AiRole { user, assistant }

class AiMessage {
  const AiMessage({required this.role, required this.content});

  final AiRole role;
  final String content;
}
