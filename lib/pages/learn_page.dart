import 'dart:convert';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../state/app_settings.dart';
import '../services/config.dart';
import '../services/tts_player.dart';

class PhraseItem {
  final String id;
  final String jp;
  final String hiragana;
  final String romaji;
  final String vi;
  final String audio;

  PhraseItem({
    required this.id,
    required this.jp,
    required this.hiragana,
    required this.romaji,
    required this.vi,
    required this.audio,
  });

  factory PhraseItem.fromJson(Map<String, dynamic> json) => PhraseItem(
        id: json['id'] as String,
        jp: json['jp'] as String,
        hiragana: json['hiragana'] as String,
        romaji: json['romaji'] as String,
        vi: json['vi'] as String,
        audio: json['audio'] as String,
      );
}

class LearnPhrasesPage extends StatefulWidget {
  const LearnPhrasesPage({super.key});

  @override
  State<LearnPhrasesPage> createState() => _LearnPhrasesPageState();
}

class _LearnPhrasesPageState extends State<LearnPhrasesPage> {
  final AudioPlayer _player = AudioPlayer();
  TtsPlayer? _tts;
  List<PhraseItem> items = [];
  int index = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() async {
    final data = await DefaultAssetBundle.of(context).loadString('assets/data/phrases.json');
    final jsonMap = json.decode(data) as Map<String, dynamic>;
    final list = (jsonMap['items'] as List<dynamic>)
        .map((e) => PhraseItem.fromJson(e as Map<String, dynamic>))
        .toList();
    setState(() => items = list);
  }

  Future<void> _play() async {
    if (items.isEmpty) return;
    final settings = context.read<AppSettings>();
    if (kProxyTtsUrl.isEmpty && !kIsWeb && items[index].audio.isNotEmpty) {
      // Prefer direct audio URL when available on mobile
      final src = UrlSource(items[index].audio);
      await _player.stop();
      await _player.setPlaybackRate(settings.speed);
      await _player.play(src);
      return;
    }
    // Prefer proxy if provided
    if (kProxyTtsUrl.isNotEmpty) {
      final url = Uri.parse(kProxyTtsUrl).replace(queryParameters: {
        'text': items[index].jp,
        'voiceName': settings.voiceName,
        'rate': settings.speed.toString(),
      }).toString();
      await _player.stop();
      await _player.setPlaybackRate(settings.speed);
      await _player.play(UrlSource(url));
      return;
    }
    // Fallback to Azure TTS bytes
    if (kAzureTtsKey.isEmpty) return;
    _tts ??= TtsPlayer(
      player: _player,
      endpoint: kAzureTtsEndpoint,
      subscriptionKey: kAzureTtsKey,
      region: kAzureTtsRegion,
    );
    await _tts!.speak(text: items[index].jp, voiceName: settings.voiceName, rate: settings.speed);
  }

  void _next() {
    if (items.isEmpty) return;
    setState(() => index = (index + 1) % items.length);
  }

  void _prev() {
    if (items.isEmpty) return;
    setState(() => index = (index - 1 + items.length) % items.length);
  }

  @override
  void dispose() {
    _player.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<AppSettings>();
    final has = items.isNotEmpty;
    final item = has ? items[index] : null;
    return Scaffold(
      appBar: AppBar(title: const Text('Học câu JP–VI')),
      body: has
          ? LayoutBuilder(
              builder: (context, constraints) {
                return SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(minHeight: constraints.maxHeight - 32),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Câu JP có thể dài: cho phép xuống dòng
                        Text(
                          item!.jp,
                          style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                          softWrap: true,
                        ),
                        const SizedBox(height: 8),
                        if (settings.showRomaji)
                          Text(
                            item.romaji,
                            style: const TextStyle(fontSize: 16, color: Colors.blueGrey),
                            softWrap: true,
                          ),
                        const SizedBox(height: 8),
                        Text(
                          item.vi,
                          style: const TextStyle(fontSize: 18),
                          softWrap: true,
                        ),
                        const SizedBox(height: 24),
                        // Nút điều khiển: dùng Wrap để không tràn trên màn nhỏ
                        Wrap(
                          spacing: 12,
                          runSpacing: 12,
                          children: [
                            ElevatedButton.icon(
                              onPressed: _prev,
                              icon: const Icon(Icons.navigate_before),
                              label: const Text('Trước đó'),
                            ),
                            ElevatedButton.icon(
                              onPressed: _play,
                              icon: const Icon(Icons.volume_up),
                              label: const Text('Phát'),
                            ),
                            ElevatedButton.icon(
                              onPressed: _next,
                              icon: const Icon(Icons.navigate_next),
                              label: const Text('Tiếp theo'),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            )
          : const Center(child: CircularProgressIndicator()),
    );
  }
}


