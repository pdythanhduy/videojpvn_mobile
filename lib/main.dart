import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'state/app_settings.dart';
import 'models/subtitle.dart';
import 'pages/learn_by_topic_page.dart';
import 'pages/topic_grid_page.dart';
import 'pages/flashcards_topics.dart';
import 'pages/listening_topics.dart';
import 'pages/favorites_page.dart';
import 'screens/flashcard_grid_screen.dart';
import 'screens/listening_list_screen.dart';

void main() {
  runApp(const AppRoot());
}

class AppRoot extends StatelessWidget {
  const AppRoot({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => AppSettings(),
      child: MaterialApp(
        title: 'JP–VI–EN Learning',
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
          useMaterial3: true,
          primarySwatch: Colors.indigo,
          fontFamily: 'Noto Sans JP',
        ),
        home: const RootTabs(),
      ),
    );
  }
}

class RootTabs extends StatefulWidget {
  const RootTabs({super.key});

  @override
  State<RootTabs> createState() => _RootTabsState();
}

class _RootTabsState extends State<RootTabs> {
  int current = 0;

  @override
  Widget build(BuildContext context) {
        final pages = <Widget>[
          const TopicGridPage(),
          const FlashcardGridScreen(),
          const ListeningListScreen(),
          const FavoritesPage(),
          const SettingsPage(),
        ];

    return Scaffold(
      body: pages[current],
      bottomNavigationBar: NavigationBar(
        selectedIndex: current,
        onDestinationSelected: (i) => setState(() => current = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.school_outlined), selectedIcon: Icon(Icons.school), label: 'Học'),
          NavigationDestination(icon: Icon(Icons.view_carousel_outlined), selectedIcon: Icon(Icons.view_carousel), label: 'Flashcards'),
          NavigationDestination(icon: Icon(Icons.headset_outlined), selectedIcon: Icon(Icons.headset), label: 'Luyện nghe'),
          NavigationDestination(icon: Icon(Icons.favorite_outlined), selectedIcon: Icon(Icons.favorite), label: 'Yêu thích'),
          NavigationDestination(icon: Icon(Icons.settings_outlined), selectedIcon: Icon(Icons.settings), label: 'Cài đặt'),
        ],
      ),
    );
  }
}

class LearnPage extends StatefulWidget {
  const LearnPage({super.key});

  @override
  State<LearnPage> createState() => _LearnPageState();
}

class _LearnPageState extends State<LearnPage> {
  Conversation? conversation;

  @override
  void initState() {
    super.initState();
    // Delay to ensure DefaultAssetBundle is available
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadSample());
  }

  Future<void> _loadSample() async {
    final data = await DefaultAssetBundle.of(context).loadString('assets/data/sample_conversation.json');
    setState(() {
      conversation = Conversation.fromJson(json.decode(data) as Map<String, dynamic>);
    });
  }

  @override
  Widget build(BuildContext context) {
    final conv = conversation;
    return SafeArea(
      child: conv == null
          ? const Center(child: CircularProgressIndicator())
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: conv.lines.length,
              itemBuilder: (context, index) {
                final line = conv.lines[index];
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(line.jp, style: const TextStyle(fontSize: 20, color: Colors.black)),
                      const SizedBox(height: 4),
                      Text(line.vi, style: const TextStyle(fontSize: 16, color: Colors.blueGrey)),
                    ],
                  ),
                );
              },
            ),
    );
  }
}

class FlashcardsPage extends StatelessWidget {
  const FlashcardsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const SafeArea(child: FlashcardTopicsPage());
  }
}

class ListeningPage extends StatelessWidget {
  const ListeningPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const SafeArea(child: ListeningTopicsPage());
  }
}

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = Provider.of<AppSettings>(context);
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text('Cài đặt giọng đọc', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          DropdownButton<String>(
            value: settings.voiceName,
            items: const [
              DropdownMenuItem(value: 'ja-JP-NanamiNeural', child: Text('Nữ: Nanami')),
              DropdownMenuItem(value: 'ja-JP-KeitaNeural', child: Text('Nam: Keita')),
            ],
            onChanged: (v) => v != null ? settings.setVoice(v) : null,
          ),
          const Divider(height: 32),
          SwitchListTile(
            value: settings.showRomaji,
            onChanged: settings.toggleRomaji,
            title: const Text('Hiển thị romaji'),
          ),
          const Divider(height: 32),
          const Text('Tốc độ phát'),
          Slider(
            value: settings.speed,
            min: 0.8,
            max: 1.2,
            divisions: 4,
            label: settings.speed.toStringAsFixed(1),
            onChanged: settings.setSpeed,
          ),
        ],
      ),
    );
  }
}
