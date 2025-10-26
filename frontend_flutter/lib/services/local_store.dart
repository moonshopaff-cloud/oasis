import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class LocalStore {
  static Future<SharedPreferences> _prefs() => SharedPreferences.getInstance();

  static Future<List<Map<String, dynamic>>> getJsonList(String key) async {
    final p = await _prefs();
    final list = p.getStringList(key) ?? const [];
    return list
        .map((s) => jsonDecode(s) as Map<String, dynamic>)
        .toList(growable: true);
  }

  static Future<void> setJsonList(
      String key, List<Map<String, dynamic>> items) async {
    final p = await _prefs();
    final list = items.map((m) => jsonEncode(m)).toList(growable: false);
    await p.setStringList(key, list);
  }
}
