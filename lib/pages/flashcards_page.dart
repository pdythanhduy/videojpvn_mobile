import 'dart:convert';
import 'dart:math';
import 'package:flutter/material.dart';

class PhraseCardItem {
  final String jp;
  final String romaji;
  final String vi;
  PhraseCardItem({required this.jp, required this.romaji, required this.vi});

  factory PhraseCardItem.fromJson(Map<String, dynamic> json) =>
      PhraseCardItem(jp: json['jp'] as String, romaji: json['romaji'] as String, vi: json['vi'] as String);
}

class FlashcardsSamplePage extends StatefulWidget {
  const FlashcardsSamplePage({super.key});

  @override
  State<FlashcardsSamplePage> createState() => _FlashcardsSamplePageState();
}

class _FlashcardsSamplePageState extends State<FlashcardsSamplePage> {
  final Random _rng = Random();
  List<PhraseCardItem> items = [];
  int index = 0;
  bool showBack = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() async {
    final data = await DefaultAssetBundle.of(context).loadString('assets/data/phrases.json');
    final jsonMap = json.decode(data) as Map<String, dynamic>;
    final list = (jsonMap['items'] as List<dynamic>)
        .map((e) => PhraseCardItem.fromJson(e as Map<String, dynamic>))
        .toList();
    setState(() => items = list);
  }

  void _next() {
    if (items.isEmpty) return;
    setState(() {
      index = (index + 1) % items.length;
      showBack = false;
    });
  }

  void _shuffle() {
    if (items.isEmpty) return;
    setState(() {
      index = _rng.nextInt(items.length);
      showBack = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final has = items.isNotEmpty;
    final item = has ? items[index] : null;
    return Scaffold(
      appBar: AppBar(title: const Text('Flashcards (Sample)')),
      body: has
          ? Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: () => setState(() => showBack = !showBack),
                      child: Card(
                        elevation: 4,
                        child: Center(
                          child: Padding(
                            padding: const EdgeInsets.all(24),
                            child: AnimatedCrossFade(
                              crossFadeState: showBack ? CrossFadeState.showSecond : CrossFadeState.showFirst,
                              duration: const Duration(milliseconds: 200),
                              firstChild: Text(item!.jp, textAlign: TextAlign.center, style: const TextStyle(fontSize: 28)),
                              secondChild: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(item!.vi, textAlign: TextAlign.center, style: const TextStyle(fontSize: 24)),
                                  const SizedBox(height: 8),
                                  Text(item.romaji, textAlign: TextAlign.center, style: const TextStyle(fontSize: 16, color: Colors.blueGrey)),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      OutlinedButton.icon(onPressed: _shuffle, icon: const Icon(Icons.shuffle), label: const Text('Ngẫu nhiên')),
                      ElevatedButton.icon(onPressed: _next, icon: const Icon(Icons.navigate_next), label: const Text('Tiếp')),
                    ],
                  ),
                ],
              ),
            )
          : const Center(child: CircularProgressIndicator()),
    );
  }
}


