import 'package:flutter/material.dart';
import '../models/topic_models.dart';
import '../data/topics_repository.dart';

class FlashcardTopicsPage extends StatefulWidget {
  const FlashcardTopicsPage({super.key});

  @override
  State<FlashcardTopicsPage> createState() => _FlashcardTopicsPageState();
}

class _FlashcardTopicsPageState extends State<FlashcardTopicsPage> {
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
      appBar: AppBar(title: const Text('Chọn chủ đề Flashcards')),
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
                  child: GridView.builder(
              padding: const EdgeInsets.all(16),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2, mainAxisSpacing: 12, crossAxisSpacing: 12, childAspectRatio: 1.2,
              ),
              itemCount: topics.length,
              itemBuilder: (_, i) {
                final t = topics[i];
                return InkWell(
                  onTap: () async {
                    final full = await _repo.loadTopicById(t.id);
                    if (!mounted) return;
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => FlashcardDeckPage(topic: full)),
                    );
                  },
                  child: Card(
                    elevation: 2,
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(t.icon, style: const TextStyle(fontSize: 24)),
                          const Spacer(),
                          Text(t.name, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                          const SizedBox(height: 4),
                          Text('Cấp độ: ${t.level}', style: const TextStyle(color: Colors.blueGrey)),
                        ],
                      ),
                    ),
                  ),
                );
              },
                  ),
                ),
              ],
            ),
    );
  }
}

class FlashcardDeckPage extends StatefulWidget {
  final Topic topic;
  const FlashcardDeckPage({super.key, required this.topic});

  @override
  State<FlashcardDeckPage> createState() => _FlashcardDeckPageState();
}

class _FlashcardDeckPageState extends State<FlashcardDeckPage> {
  int index = 0;
  bool back = false;

  void _prev() {
    setState(() {
      index = (index - 1 + widget.topic.words.length) % widget.topic.words.length;
      back = false;
    });
  }

  void _next() {
    setState(() {
      index = (index + 1) % widget.topic.words.length;
      back = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final w = widget.topic.words[index];
    return Scaffold(
      appBar: AppBar(title: Text('${widget.topic.icon} ${widget.topic.name}')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Expanded(
              child: GestureDetector(
                onTap: () => setState(() => back = !back),
                child: Card(
                  elevation: 4,
                  child: Center(
                    child: AnimatedCrossFade(
                      crossFadeState: back ? CrossFadeState.showSecond : CrossFadeState.showFirst,
                      duration: const Duration(milliseconds: 200),
                      firstChild: Text(w.surface, style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold)),
                      secondChild: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(w.romaji, style: const TextStyle(fontSize: 16, color: Colors.blueGrey)),
                          const SizedBox(height: 6),
                          Text(w.vi, style: const TextStyle(fontSize: 20)),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                OutlinedButton.icon(onPressed: _prev, icon: const Icon(Icons.navigate_before), label: const Text('Trước')),
                ElevatedButton.icon(onPressed: _next, icon: const Icon(Icons.navigate_next), label: const Text('Tiếp')),
              ],
            ),
          ],
        ),
      ),
    );
  }
}


