import 'package:flutter/widgets.dart';

typedef TranslationsMap = Map<String, Map<String, String>>;

const TranslationsMap _messages = {
  'fr': <String, String>{},
};

extension SimpleI18n on BuildContext {
  String t(String key, String fallback) {
    final locale = Localizations.maybeLocaleOf(this)?.languageCode ?? 'fr';
    return _messages[locale]?[key] ??
        _messages['fr']?[key] ??
        fallback;
  }
}

