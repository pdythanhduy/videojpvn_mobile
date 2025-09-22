import 'dart:convert';
import 'package:http/http.dart' as http;

/// Azure Cognitive Services Text-to-Speech client (simplified)
/// Wire your Azure key/region and voice in Settings, then call synthesizeToUrl.
/// In production, proxy this via a backend to avoid exposing keys in-app.
class AzureTtsService {
  final String endpoint; // e.g., https://<region>.tts.speech.microsoft.com/cognitiveservices/v1
  final String subscriptionKey; // DO NOT hardcode in production
  final String region; // e.g., japaneast

  const AzureTtsService({
    required this.endpoint,
    required this.subscriptionKey,
    required this.region,
  });

  /// Return an audio bytes stream (mp3) for the given text and voice
  /// voice: e.g., "ja-JP-NanamiNeural" (female), "ja-JP-KeitaNeural" (male)
  Future<List<int>> synthesizeToMp3Bytes({
    required String text,
    String voiceName = 'ja-JP-NanamiNeural',
    String style = 'general',
    String rate = '+0%',
  }) async {
    final headers = <String, String>{
      'Ocp-Apim-Subscription-Key': subscriptionKey,
      'Ocp-Apim-Subscription-Region': region,
      'Content-Type': 'application/ssml+xml',
      'X-Microsoft-OutputFormat': 'audio-24khz-48kbitrate-mono-mp3',
      'User-Agent': 'videojpvn-mobile-app',
    };

    final ssml = _buildSsml(text: text, voiceName: voiceName, style: style, rate: rate);
    final resp = await http.post(Uri.parse(endpoint), headers: headers, body: ssml);
    if (resp.statusCode != 200) {
      throw Exception('Azure TTS failed ${resp.statusCode}: ${resp.body}');
    }
    return resp.bodyBytes;
  }

  String _buildSsml({required String text, required String voiceName, required String style, required String rate}) {
    final escaped = const HtmlEscape().convert(text);
    return '''
<speak version="1.0" xml:lang="ja-JP">
  <voice xml:lang="ja-JP" name="$voiceName">
    <prosody rate="$rate">
      $escaped
    </prosody>
  </voice>
</speak>
''';
  }
}


