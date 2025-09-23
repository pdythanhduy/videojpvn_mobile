import 'package:flutter/material.dart';
import '../models/topic_models.dart';
import '../models/topic_progress.dart';
import '../data/topics_repository.dart';
import '../widgets/listening_item.dart';
import '../pages/listening_topics.dart';

class ListeningListScreen extends StatefulWidget {
  const ListeningListScreen({super.key});

  @override
  State<ListeningListScreen> createState() => _ListeningListScreenState();
}

class _ListeningListScreenState extends State<ListeningListScreen> {
  List<Topic>? topics;
  String selectedLevel = 'All';
  final TopicsRepository _repo = TopicsRepository();
  final Map<String, TopicProgress> _progressMap = {};
  String? _currentlyPlayingId;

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

  void _updateProgress(String topicId, double listeningProgress) {
    setState(() {
      final progress = _progressMap[topicId]!;
      final isCompleted = listeningProgress >= 1.0;
      _progressMap[topicId] = progress.copyWith(
        listeningProgress: listeningProgress,
        isCompleted: isCompleted,
      );
    });
  }

  void _playTopic(Topic topic) async {
    setState(() {
      _currentlyPlayingId = topic.id;
    });
    
    // Navigate to listening detail page
    final fullTopic = await _repo.loadTopicById(topic.id);
    if (!mounted) return;
    
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ListeningDetailByTopicPage(topic: fullTopic),
      ),
    );
    
    setState(() {
      _currentlyPlayingId = null;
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
          'Luyện nghe',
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

          // List
          Expanded(
            child: filteredTopics.isEmpty
                ? _buildEmptyState()
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: filteredTopics.length,
                    itemBuilder: (context, index) {
                      final topic = filteredTopics[index];
                      final progress = _progressMap[topic.id];
                      final isPlaying = _currentlyPlayingId == topic.id;
                      final isCompleted = progress?.isCompleted ?? false;
                      
                      return ListeningItem(
                        topic: topic,
                        progress: progress,
                        isPlaying: isPlaying,
                        isCompleted: isCompleted,
                        onPlay: () {
                          if (isPlaying) {
                            setState(() {
                              _currentlyPlayingId = null;
                            });
                          } else {
                            _playTopic(topic);
                          }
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
            '🎧',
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
