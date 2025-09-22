import 'dart:math';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/topic_models.dart';
import '../state/app_settings.dart';
import '../data/topics_repository.dart';

class ListeningTopicsPage extends StatefulWidget {
  const ListeningTopicsPage({super.key});

  @override
  State<ListeningTopicsPage> createState() => _ListeningTopicsPageState();
}

class _ListeningTopicsPageState extends State<ListeningTopicsPage> {
  List<Topic>? indexOnly;
  final TopicsRepository _repo = TopicsRepository();
  String _levelFilter = 'All';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() async {
    final idx = await _repo.loadIndex();
    setState(() => indexOnly = idx);
  }

  @override
  Widget build(BuildContext context) {
    final topics = (indexOnly ?? []).where((t) => _levelFilter == 'All' || t.level == _levelFilter).toList();
    return Scaffold(
      appBar: AppBar(title: const Text('Chọn chủ đề Luyện nghe')),
      body: indexOnly == null
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                  child: Wrap(
                    spacing: 8,
                    children: ['All', 'N5', 'N4', 'N3', 'N2', 'N1']
                        .map((lv) => ChoiceChip(
                              label: Text(lv),
                              selected: _levelFilter == lv,
                              onSelected: (sel) => setState(() => _levelFilter = sel ? lv : _levelFilter),
                            ))
                        .toList(),
                  ),
                ),
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: topics.length,
                    itemBuilder: (_, i) {
                      final t = topics[i];
                      return ListTile(
                        leading: Text(t.icon, style: const TextStyle(fontSize: 22)),
                        title: Text(t.name, style: const TextStyle(fontWeight: FontWeight.w600)),
                        subtitle: Text('Cấp độ: ${t.level}'),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () async {
                          final full = await _repo.loadTopicById(t.id);
                          if (!mounted) return;
                          Navigator.push(context, MaterialPageRoute(builder: (_) => ListeningDetailByTopicPage(topic: full)));
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
    );
  }
}

class ListeningDetailByTopicPage extends StatefulWidget {
  final Topic topic;
  const ListeningDetailByTopicPage({super.key, required this.topic});

  @override
  State<ListeningDetailByTopicPage> createState() => _ListeningDetailByTopicPageState();
}

class _ListeningDetailByTopicPageState extends State<ListeningDetailByTopicPage> {
  final AudioPlayer _player = AudioPlayer();
  final Random _rng = Random();
  Set<int> revealed = {};
  bool quizMode = false;

  Future<void> _play(TopicSentence s) async {
    final settings = context.read<AppSettings>();
    final src = kIsWeb
        ? UrlSource('http://localhost:3002/tts?text=' + Uri.encodeComponent(s.jp) + '&voiceName=' + Uri.encodeComponent(settings.voiceName))
        : UrlSource(s.audio);
    await _player.stop();
    await _player.setPlaybackRate(settings.speed);
    await _player.play(src);
  }

  List<String> _threeOptions(TopicSentence correct, List<TopicSentence> all) {
    final options = <String>{correct.vi};
    while (options.length < 3 && all.length > options.length) {
      options.add(all[_rng.nextInt(all.length)].vi);
    }
    final list = options.toList();
    list.shuffle();
    return list;
  }

  @override
  void dispose() {
    _player.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final sentences = widget.topic.sentences;
    return Scaffold(
      appBar: AppBar(
        title: Text('${widget.topic.icon} ${widget.topic.name}'),
        actions: [
          IconButton(
            onPressed: () => setState(() => quizMode = !quizMode),
            icon: Icon(quizMode ? Icons.quiz : Icons.quiz_outlined),
            tooltip: 'Quiz mode',
          ),
        ],
      ),
      body: ListView.separated(
        padding: const EdgeInsets.all(16),
        separatorBuilder: (_, __) => const SizedBox(height: 12),
        itemCount: sentences.length,
        itemBuilder: (_, i) {
          final s = sentences[i];
          final isShown = revealed.contains(i);
          return Card(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(s.jp, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      ElevatedButton.icon(onPressed: () => _play(s), icon: const Icon(Icons.play_arrow), label: const Text('Phát')),
                      const SizedBox(width: 8),
                      OutlinedButton.icon(
                        onPressed: () => setState(() {
                          if (isShown) {
                            revealed.remove(i);
                          } else {
                            revealed.add(i);
                          }
                        }),
                        icon: Icon(isShown ? Icons.visibility_off : Icons.visibility),
                        label: Text(isShown ? 'Ẩn đáp án' : 'Hiện đáp án'),
                      ),
                    ],
                  ),
                  if (!quizMode && isShown) ...[
                    const SizedBox(height: 8),
                    Text(s.romaji, style: const TextStyle(color: Colors.blueGrey)),
                    const SizedBox(height: 4),
                    Text(s.vi),
                  ],
                  if (quizMode) ...[
                    const SizedBox(height: 12),
                    Builder(builder: (_) {
                      final options = _threeOptions(s, sentences);
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: options.map((opt) {
                          final correct = opt == s.vi;
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 6),
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: isShown ? (correct ? Colors.green : Colors.red.shade400) : null,
                              ),
                              onPressed: () => setState(() => revealed.add(i)),
                              child: Text(opt),
                            ),
                          );
                        }).toList(),
                      );
                    }),
                  ],
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}


