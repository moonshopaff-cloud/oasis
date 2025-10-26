/// ============================================================================
/// Oasis Universe IA v2026.1 - AI feature flags
/// Central place to toggle IA capabilities (foundation only in this patch).
/// ============================================================================

class AiFlags {
  /// Master toggle for any IA powered workflow.
  static const bool enabled = false;

  /// Keep the coach UI hidden until v2026.2.
  static const bool showCoach = false;

  /// Copilot experiences (CRM, Stock, Support) are postponed to v2026.2.
  static const bool showCopilots = false;

  /// Disable automated IA suggestions for now.
  static const bool enableAutoSuggestions = false;

  /// RAG and summarisation are kept off even if modules are activated.
  static const bool enableRAG = false;
  static const bool enableSummarization = false;

  /// Base endpoint for the AI proxy, overridable with --dart-define.
  static const String aiServiceBaseUrl = String.fromEnvironment(
    'AI_BASE_URL',
    defaultValue: 'http://localhost:8000',
  );

  static bool isFeatureEnabled(String feature) {
    if (!enabled) return false;

    switch (feature) {
      case 'coach':
        return showCoach;
      case 'copilots':
        return showCopilots;
      case 'auto_suggestions':
        return enableAutoSuggestions;
      case 'rag':
        return enableRAG;
      case 'summarization':
        return enableSummarization;
      default:
        return false;
    }
  }

  static String getDisabledMessage(String feature) {
    if (!enabled) {
      return 'Les fonctionnalites IA ne sont pas encore activees. '
          'Contactez votre administrateur pour plus dinformations.';
    }

    if (feature == 'copilots') {
      return 'Les copilots IA arrivent dans la version v2026.2. '
          'Activez deja les modules IA dans le Marketplace pour preparer la bascule.';
    }

    return 'Cette fonctionnalite IA nest pas encore disponible.';
  }
}

