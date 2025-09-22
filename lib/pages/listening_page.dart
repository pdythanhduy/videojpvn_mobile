import 'dart:convert';
import 'dart:math';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../state/app_settings.dart';

class ListeningSamplePage extends StatefulWidget {
  const ListeningSamplePage({super.key});

  @override
  State<ListeningSamplePage> createState() => _ListeningSamplePageState();
}

class _ListeningSamplePageState extends State<ListeningSamplePage> {
  final AudioPlayer _player = AudioPlayer();
  final Random _rng = Random();
  List<Map<String, dynamic>> items = [];
  int idx = 0;
  bool revealed = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() async {
    final data = await DefaultAssetBundle.of(context).loadString('assets/data/phrases.json');
    final map = json.decode(data) as Map<String, dynamic>;
    setState(() => items = (map['items'] as List).cast<Map<String, dynamic>>());
  }

  Future<void> _play() async {
    if (items.isEmpty) return;
    final settings = context.read<AppSettings>();
    final jp = items[idx]['jp'] as String;
    final src = kIsWeb
        ? UrlSource('http://localhost:3002/tts?text=' + Uri.encodeComponent(jp) + '&voiceName=' + Uri.encodeComponent(settings.voiceName))
        : UrlSource(items[idx]['audio'] as String);
    await _player.stop();
    await _player.setPlaybackRate(settings.speed);
    await _player.play(src);
  }

  void _randomNext() {
    if (items.isEmpty) return;
    setState(() {
      idx = _rng.nextInt(items.length);
      revealed = false;
    });
  }

  @override
  void dispose() {
    _player.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final has = items.isNotEmpty;
    final item = has ? items[idx] : null;
    return Scaffold(
      appBar: AppBar(title: const Text('Luyện nghe (Sample)')),
      body: has
          ? Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ElevatedButton.icon(onPressed: _play, icon: const Icon(Icons.play_arrow), label: const Text('Phát audio')),
                  const SizedBox(height: 16),
                  OutlinedButton.icon(onPressed: () => setState(() => revealed = true), icon: const Icon(Icons.visibility), label: const Text('Hiện đáp án')),
                  if (revealed) ...[
                    const SizedBox(height: 12),
                    Text(item!['jp'] as String, style: const TextStyle(fontSize: 22)),
                    const SizedBox(height: 4),
                    Text(item['romaji'] as String, style: const TextStyle(color: Colors.blueGrey)),
                    const SizedBox(height: 8),
                    Text(item['vi'] as String, style: const TextStyle(fontSize: 18)),
                  ],
                  const Spacer(),
                  ElevatedButton.icon(onPressed: _randomNext, icon: const Icon(Icons.shuffle), label: const Text('Câu ngẫu nhiên')),
                ],
              ),
            )
          : const Center(child: CircularProgressIndicator()),
    );
  }
}


