import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/topic_models.dart';
import '../data/topics_repository.dart';
import '../state/app_settings.dart';

class LearnByTopicPage extends StatefulWidget {
  const LearnByTopicPage({super.key});

  @override
  State<LearnByTopicPage> createState() => _LearnByTopicPageState();
}

class _LearnByTopicPageState extends State<LearnByTopicPage> {
  final AudioPlayer _player = AudioPlayer();
  TopicsData? data;
  List<Topic>? indexOnly; // topics without payload
  int topicIdx = 0;
  int sentenceIdx = 0;
  final Set<String> _selectedTopicIds = {};
  final TopicsRepository _repo = TopicsRepository();
  String _levelFilter = 'All'; // All, N5, N4, N3, N2, N1

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() async {
    // Load lightweight index
    final idx = await _repo.loadIndex();
    setState(() => indexOnly = idx);
  }

  Topic? get topic => (indexOnly?.isNotEmpty ?? false) ? indexOnly![topicIdx] : null;

  List<MapEntry<Topic, TopicSentence>> get _selectedSentences {
    final chosenIds = _selectedTopicIds.isEmpty
        ? [if (topic != null) topic!.id]
        : _selectedTopicIds.toList();
    final result = <MapEntry<Topic, TopicSentence>>[];
    for (final id in chosenIds) {
      final full = _topicCache[id];
      if (full == null) {
        // Kick off async load and update UI when done
        _loadTopic(id).then((_) {
          if (mounted) setState(() {});
        });
        continue;
      }
      for (final s in full.sentences) {
        result.add(MapEntry(full, s));
      }
    }
    return result;
  }

  MapEntry<Topic, TopicSentence>? get _currentPair {
    final list = _selectedSentences;
    if (list.isEmpty) return null;
    return list[sentenceIdx.clamp(0, list.length - 1)];
  }

  Future<void> _play() async {
    final settings = context.read<AppSettings>();
    final sent = _currentPair?.value;
    if (sent == null) return;
    final src = kIsWeb
        ? UrlSource('http://localhost:3002/tts?text=' + Uri.encodeComponent(sent.jp) + '&voiceName=' + Uri.encodeComponent(settings.voiceName))
        : UrlSource(sent.audio);
    await _player.stop();
    await _player.setPlaybackRate(settings.speed);
    await _player.play(src);
  }

  void _prev() {
    final total = _selectedSentences.length;
    if (total == 0) return;
    setState(() => sentenceIdx = (sentenceIdx - 1 + total) % total);
  }

  void _next() {
    final total = _selectedSentences.length;
    if (total == 0) return;
    setState(() => sentenceIdx = (sentenceIdx + 1) % total);
  }

  Color _posColor(String pos) {
    switch (pos) {
      case 'noun':
        return Colors.indigo;
      case 'verb':
        return Colors.green;
      case 'adj':
        return Colors.orange;
      default:
        return Colors.blueGrey;
    }
  }

  @override
  void dispose() {
    _player.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<AppSettings>();
    final pair = _currentPair;
    final t = pair?.key ?? topic;
    final s = pair?.value;
    return Scaffold(
      appBar: AppBar(title: Text(t != null ? '${t.icon} ${t.name} (${t.level})' : 'Học câu JP–VI')),
      body: (indexOnly == null)
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                // Level filter
                Wrap(
                  spacing: 8,
                  children: ['All', 'N5', 'N4', 'N3', 'N2', 'N1']
                      .map((lv) => ChoiceChip(
                            label: Text(lv),
                            selected: _levelFilter == lv,
                            onSelected: (sel) {
                              if (!sel) return;
                              setState(() {
                                _levelFilter = lv;
                                _selectedTopicIds.clear();
                                sentenceIdx = 0;
                              });
                            },
                          ))
                      .toList(),
                ),
                const SizedBox(height: 12),
                if ((indexOnly ?? []).isNotEmpty) ...[
                  const Text('Chọn chủ đề học', style: TextStyle(fontWeight: FontWeight.w600)),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      ...(indexOnly!
                              .where((tp) => _levelFilter == 'All' || (tp.level == _levelFilter))
                              .map((tp) => FilterChip(
                            label: Text('${tp.icon} ${tp.name} (${tp.level})'),
                            selected: _selectedTopicIds.contains(tp.id),
                            onSelected: (sel) {
                              setState(() {
                                if (sel) {
                                  _selectedTopicIds.add(tp.id);
                                } else {
                                  _selectedTopicIds.remove(tp.id);
                                }
                                sentenceIdx = 0;
                              });
                            },
                          )))
                    ],
                  ),
                  const Divider(height: 24),
                ],
                if (s != null) ...[
                  Text(s.jp, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 6),
                  if (settings.showRomaji) Text(s.romaji, style: const TextStyle(fontSize: 14, color: Colors.grey)),
                  const SizedBox(height: 8),
                  Text(s.vi, style: const TextStyle(fontSize: 18)),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      OutlinedButton.icon(onPressed: _prev, icon: const Icon(Icons.navigate_before), label: const Text('Trước đó')),
                      ElevatedButton.icon(onPressed: _play, icon: const Icon(Icons.volume_up), label: const Text('Phát')),
                      OutlinedButton.icon(onPressed: _next, icon: const Icon(Icons.navigate_next), label: const Text('Tiếp theo')),
                    ],
                  ),
                ],
                const SizedBox(height: 20),
                ...(() {
                  final chosenIds = _selectedTopicIds.isEmpty
                      ? [if (topic != null) topic!.id]
                      : _selectedTopicIds.toList();
                  return chosenIds.expand((id) {
                    final full = _topicCache[id];
                    if (full == null) return [const SizedBox.shrink()];
                    return [
                      Text('${full.icon} ${full.name}', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 12,
                        runSpacing: 12,
                        children: full.words.map((w) {
                            return SizedBox(
                              width: 280,
                              child: Card(
                                elevation: 2,
                                child: Padding(
                                  padding: const EdgeInsets.all(12),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Text(w.surface, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                                          const Spacer(),
                                          Chip(
                                            label: Text(w.pos),
                                            backgroundColor: _posColor(w.pos).withOpacity(0.12),
                                            labelStyle: TextStyle(color: _posColor(w.pos)),
                                            visualDensity: VisualDensity.compact,
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 4),
                                      if (settings.showRomaji) Text(w.romaji, style: const TextStyle(fontSize: 12, color: Colors.grey)),
                                      const SizedBox(height: 6),
                                      Text(w.vi, style: const TextStyle(fontSize: 14)),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          }).toList(),
                      ),
                      const SizedBox(height: 16),
                    ];
                  }).toList();
                })(),
              ],
            ),
    );
  }
}

// Simple in-memory cache for loaded topics
final Map<String, Topic> _topicCache = {};

Future<Topic> _loadTopic(String id) async {
  final repo = TopicsRepository();
  final topic = await repo.loadTopicById(id);
  _topicCache[id] = topic;
  return topic;
}


