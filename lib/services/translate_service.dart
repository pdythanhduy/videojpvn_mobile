import 'dart:convert';
import 'package:http/http.dart' as http;

/// Simple translation service stub.
/// Prefer calling a backend proxy that wraps Google Translate API to hide keys.
class TranslateService {
  final String baseUrl; // your backend, e.g., https://your.domain/api

  const TranslateService({required this.baseUrl});

  Future<String> translate({
    required String text,
    required String source,
    required String target,
  }) async {
    final uri = Uri.parse('$baseUrl/translate');
    final resp = await http.post(uri,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'text': text, 'source': source, 'target': target}));
    if (resp.statusCode != 200) {
      throw Exception('Translate failed ${resp.statusCode}: ${resp.body}');
    }
    final data = jsonDecode(resp.body) as Map<String, dynamic>;
    return data['translated'] as String;
  }
}


