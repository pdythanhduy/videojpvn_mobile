import 'package:flutter/material.dart';
import '../models/topic_models.dart';
import '../models/topic_progress.dart';
import '../data/topics_repository.dart';
import '../widgets/topic_card.dart';
import '../pages/flashcard_deck_page.dart';

class FlashcardGridScreen extends StatefulWidget {
  const FlashcardGridScreen({super.key});

  @override
  State<FlashcardGridScreen> createState() => _FlashcardGridScreenState();
}

class _FlashcardGridScreenState extends State<FlashcardGridScreen> {
  List<Topic>? topics;
  String selectedLevel = 'All';
  final TopicsRepository _repo = TopicsRepository();
  final Map<String, TopicProgress> _progressMap = {};

  @override
  void initState() {
    super.initState();
    _loadTopics();
  }

  Future<void> _loadTopics() async {
    final topicsData = await _repo.loadIndex();
    setState(() {
      topics = topicsData;
      // Initialize progress for each topic
      for (final topic in topicsData) {
        _progressMap[topic.id] = TopicProgress(
          topicId: topic.id,
          completedWords: 0,
          totalWords: topic.words.length,
          completedSentences: 0,
          totalSentences: topic.sentences.length,
          isCompleted: false,
          listeningProgress: 0.0,
        );
      }
    });
  }

  Color _getLevelColor(String level) {
    switch (level) {
      case 'N5':
        return const Color(0xFF22c55e);
      case 'N4':
        return const Color(0xFF3b82f6);
      case 'N3':
        return const Color(0xFFf97316);
      case 'N2':
        return const Color(0xFFef4444);
      case 'N1':
        return const Color(0xFFa855f7);
      default:
        return Colors.grey;
    }
  }

  List<Topic> get filteredTopics {
    if (topics == null) return [];
    if (selectedLevel == 'All') return topics!;
    return topics!.where((topic) => topic.level == selectedLevel).toList();
  }

  List<String> get availableLevels {
    if (topics == null) return ['All'];
    final levels = topics!.map((topic) => topic.level).toSet().toList();
    levels.sort();
    return ['All', ...levels];
  }

  void _updateProgress(String topicId, int completedWords) {
    setState(() {
      final progress = _progressMap[topicId]!;
      final isCompleted = completedWords >= progress.totalWords;
      _progressMap[topicId] = progress.copyWith(
        completedWords: completedWords,
        isCompleted: isCompleted,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    if (topics == null) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: const Text(
          'Flashcards',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        backgroundColor: Colors.indigo,
        elevation: 0,
        centerTitle: true,
      ),
      body: Column(
        children: [
          // Filter Buttons
          Container(
            padding: const EdgeInsets.all(16),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: availableLevels.map((level) {
                  final isSelected = selectedLevel == level;
                  final levelColor = level == 'All' 
                      ? Colors.indigo 
                      : _getLevelColor(level);
                      
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: FilterChip(
                      label: Text(
                        level,
                        style: TextStyle(
                          color: isSelected ? Colors.white : const Color(0xFF6B7280),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      selected: isSelected,
                      onSelected: (selected) {
                        setState(() {
                          selectedLevel = level;
                        });
                      },
                      backgroundColor: Colors.white,
                      selectedColor: levelColor,
                      checkmarkColor: Colors.white,
                      side: BorderSide(
                        color: isSelected ? levelColor : const Color(0xFFD1D5DB),
                        width: 1,
                      ),
                      elevation: isSelected ? 2 : 0,
                      shadowColor: levelColor.withOpacity(0.3),
                    ),
                  );
                }).toList(),
              ),
            ),
          ),

          // Grid
          Expanded(
            child: filteredTopics.isEmpty
                ? _buildEmptyState()
                : GridView.builder(
                    padding: const EdgeInsets.all(16),
                    gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                      maxCrossAxisExtent: 240, // tự co số cột theo màn hình
                      childAspectRatio: 0.8,
                      crossAxisSpacing: 16,
                      mainAxisSpacing: 16,
                    ),
                    itemCount: filteredTopics.length,
                    itemBuilder: (context, index) {
                      final topic = filteredTopics[index];
                      final progress = _progressMap[topic.id];
                      
                      return TopicCard(
                        topic: topic,
                        progress: progress,
                        showProgress: true,
                        onTap: () async {
                          final fullTopic = await _repo.loadTopicById(topic.id);
                          if (!mounted) return;
                          
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => FlashcardDeckPage(
                                topic: fullTopic,
                                onProgressUpdate: (completedWords) {
                                  _updateProgress(topic.id, completedWords);
                                },
                              ),
                            ),
                          );
                        },
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text(
            '📚',
            style: TextStyle(fontSize: 64),
          ),
          const SizedBox(height: 16),
          Text(
            'Không có chủ đề nào',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w600,
              color: Colors.grey[600],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            selectedLevel == 'All' 
                ? 'Chưa có chủ đề nào được tải' 
                : 'Không có chủ đề nào ở cấp độ $selectedLevel',
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey[500],
            ),
          ),
        ],
      ),
    );
  }
}
