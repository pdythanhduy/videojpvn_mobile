import 'package:audioplayers/audioplayers.dart';
import 'dart:typed_data';
import 'azure_tts_service.dart';

/// Simple TTS player that calls Azure Speech and plays the returned bytes
class TtsPlayer {
  final AudioPlayer _player;
  final AzureTtsService _azure;

  TtsPlayer({
    required AudioPlayer player,
    required String endpoint,
    required String subscriptionKey,
    required String region,
  }) : _player = player,
       _azure = AzureTtsService(endpoint: endpoint, subscriptionKey: subscriptionKey, region: region);

  Future<void> speak({required String text, required String voiceName, double rate = 1.0}) async {
    final bytes = await _azure.synthesizeToMp3Bytes(text: text, voiceName: voiceName, rate: '${(rate * 100 - 100).toStringAsFixed(0)}%');
    await _player.stop();
    await _player.setPlaybackRate(rate);
    await _player.play(BytesSource(Uint8List.fromList(bytes)));
  }
}


