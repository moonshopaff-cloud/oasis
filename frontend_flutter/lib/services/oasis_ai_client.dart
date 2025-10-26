import 'dart:convert';
import 'package:http/http.dart' as http;

const String _defaultBase = String.fromEnvironment('OASIS_AI_BASE_URL',
    defaultValue: 'http://localhost:8085');

class OasisAIClient {
  final String baseUrl;
  OasisAIClient({String? baseUrl}) : baseUrl = baseUrl ?? _defaultBase;

  Future<Map<String, dynamic>> health() async {
    final r = await http.get(Uri.parse('$baseUrl/api/health'));
    return jsonDecode(utf8.decode(r.bodyBytes));
  }

  Future<List<String>> modules() async {
    final r = await http.get(Uri.parse('$baseUrl/api/license/modules'));
    final data = jsonDecode(utf8.decode(r.bodyBytes)) as Map<String, dynamic>;
    return (data['modules'] as List).map((e) => e.toString()).toList();
  }

  Future<Map<String, dynamic>> licenseStatus(String companyId) async {
    final r = await http.post(Uri.parse('$baseUrl/api/license/status'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'company_id': companyId}));
    return jsonDecode(utf8.decode(r.bodyBytes));
  }

  Future<String> generate(String prompt,
      {String system =
          'You are Oasis AI Copilot. Be concise and helpful.'}) async {
    final r = await http.post(Uri.parse('$baseUrl/api/generate'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'prompt': prompt, 'system': system}));
    final data = jsonDecode(utf8.decode(r.bodyBytes));
    return data['completion'] ?? '';
  }

  Future<String> summarize(String text,
      {String style = 'bullet', int maxTokens = 256}) async {
    final r = await http.post(Uri.parse('$baseUrl/api/summarize'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(
            {'text': text, 'style': style, 'max_tokens': maxTokens}));
    final data = jsonDecode(utf8.decode(r.bodyBytes));
    return data['summary'] ?? '';
  }

  // Watchdog
  Future<Map<String, dynamic>> watchdogHealth() async {
    final r = await http.get(Uri.parse('$baseUrl/api/watchdog/health'));
    return jsonDecode(utf8.decode(r.bodyBytes));
  }

  Future<Map<String, dynamic>> watchdogReport() async {
    final r = await http.get(Uri.parse('$baseUrl/api/watchdog/report'));
    return jsonDecode(utf8.decode(r.bodyBytes));
  }

  Future<int> watchdogPushLogs(List<Map<String, dynamic>> items) async {
    final r = await http.post(Uri.parse('$baseUrl/api/watchdog/logs'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'items': items}));
    final data = jsonDecode(utf8.decode(r.bodyBytes));
    return (data['accepted'] as num).toInt();
  }

  Future<Map<String, dynamic>> watchdogDiagnose({String? note}) async {
    final r = await http.post(Uri.parse('$baseUrl/api/watchdog/diagnose'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'note': note}));
    return jsonDecode(utf8.decode(r.bodyBytes));
  }
}
