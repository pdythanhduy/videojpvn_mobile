import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:provider/provider.dart';
import 'package:audioplayers/audioplayers.dart';
import '../models/topic_models.dart';
import '../models/favorite_item.dart';
import '../data/topics_repository.dart';
import '../services/favorites_service.dart';
import '../state/app_settings.dart';

class TopicDetailPage extends StatefulWidget {
  final String topicId;
  
  const TopicDetailPage({
    super.key,
    required this.topicId,
  });

  @override
  State<TopicDetailPage> createState() => _TopicDetailPageState();
}

class _TopicDetailPageState extends State<TopicDetailPage> with TickerProviderStateMixin {
  Topic? topic;
  late TabController _tabController;
  final TopicsRepository _repo = TopicsRepository();
  final AudioPlayer _player = AudioPlayer();
  final FavoritesService _favoritesService = FavoritesService();
  final Map<String, bool> _favoriteStatus = {};

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _loadTopic();
  }

  @override
  void dispose() {
    _tabController.dispose();
    _player.dispose();
    super.dispose();
  }

  Future<void> _loadTopic() async {
    try {
      final loadedTopic = await _repo.loadTopicById(widget.topicId);
      setState(() {
        topic = loadedTopic;
      });
      
      // Load favorite status for all words and sentences
      await _loadFavoriteStatus();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Lỗi tải chủ đề: $e')),
        );
      }
    }
  }

  Future<void> _loadFavoriteStatus() async {
    if (topic == null) return;
    
    // Check favorite status for words
    for (final word in topic!.words) {
      final wordId = '${topic!.id}_word_${word.surface}';
      final isFavorite = await _favoritesService.isFavorite(wordId);
      _favoriteStatus[wordId] = isFavorite;
    }
    
    // Check favorite status for sentences
    for (final sentence in topic!.sentences) {
      final sentenceId = '${topic!.id}_sentence_${sentence.jp.hashCode}';
      final isFavorite = await _favoritesService.isFavorite(sentenceId);
      _favoriteStatus[sentenceId] = isFavorite;
    }
    
    if (mounted) {
      setState(() {});
    }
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

  Color _getPosColor(String pos) {
    switch (pos.toLowerCase()) {
      case 'noun':
        return Colors.indigo;
      case 'verb':
        return Colors.green;
      case 'adj':
      case 'adjective':
        return Colors.orange;
      case 'adverb':
        return Colors.purple;
      default:
        return Colors.blueGrey;
    }
  }

  Future<void> _playWordAudio(TopicWord word) async {
    try {
      final settings = context.read<AppSettings>();
      
      // Show loading indicator
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Đang phát âm thanh...'),
          duration: Duration(seconds: 1),
        ),
      );
      
      if (kIsWeb) {
        // Use TTS for web
        final ttsUrl = 'http://localhost:3002/tts?text=' + 
            Uri.encodeComponent(word.surface) + 
            '&voiceName=' + Uri.encodeComponent(settings.voiceName);
        
        await _player.stop();
        await _player.setPlaybackRate(settings.speed);
        await _player.play(UrlSource(ttsUrl));
      } else {
        // Use local audio file for mobile
        if (word.audio.isNotEmpty) {
          await _player.stop();
          await _player.setPlaybackRate(settings.speed);
          await _player.play(UrlSource(word.audio));
        } else {
          // Fallback to TTS if no audio file
          final ttsUrl = 'http://localhost:3002/tts?text=' + 
              Uri.encodeComponent(word.surface) + 
              '&voiceName=' + Uri.encodeComponent(settings.voiceName);
          
          await _player.stop();
          await _player.setPlaybackRate(settings.speed);
          await _player.play(UrlSource(ttsUrl));
        }
      }
    } catch (e) {
      // Show error message
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Lỗi phát âm thanh: $e'),
          backgroundColor: Colors.red,
          duration: const Duration(seconds: 3),
        ),
      );
    }
  }

  Future<void> _playSentenceAudio(TopicSentence sentence) async {
    try {
      final settings = context.read<AppSettings>();
      
      // Show loading indicator
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Đang phát âm thanh...'),
          duration: Duration(seconds: 1),
        ),
      );
      
      if (kIsWeb) {
        // Use TTS for web
        final ttsUrl = 'http://localhost:3002/tts?text=' + 
            Uri.encodeComponent(sentence.jp) + 
            '&voiceName=' + Uri.encodeComponent(settings.voiceName);
        
        await _player.stop();
        await _player.setPlaybackRate(settings.speed);
        await _player.play(UrlSource(ttsUrl));
      } else {
        // Use local audio file for mobile
        if (sentence.audio.isNotEmpty) {
          await _player.stop();
          await _player.setPlaybackRate(settings.speed);
          await _player.play(UrlSource(sentence.audio));
        } else {
          // Fallback to TTS if no audio file
          final ttsUrl = 'http://localhost:3002/tts?text=' + 
              Uri.encodeComponent(sentence.jp) + 
              '&voiceName=' + Uri.encodeComponent(settings.voiceName);
          
          await _player.stop();
          await _player.setPlaybackRate(settings.speed);
          await _player.play(UrlSource(ttsUrl));
        }
      }
    } catch (e) {
      // Show error message
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Lỗi phát âm thanh: $e'),
          backgroundColor: Colors.red,
          duration: const Duration(seconds: 3),
        ),
      );
    }
  }

  Future<void> _toggleWordFavorite(TopicWord word) async {
    final wordId = '${topic!.id}_word_${word.surface}';
    final isCurrentlyFavorite = _favoriteStatus[wordId] ?? false;
    
    try {
      if (isCurrentlyFavorite) {
        // Remove from favorites
        final success = await _favoritesService.removeFromFavorites(wordId);
        if (success) {
          setState(() {
            _favoriteStatus[wordId] = false;
          });
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Đã xóa khỏi yêu thích')),
          );
        }
      } else {
        // Add to favorites
        final favoriteItem = FavoriteItem(
          id: wordId,
          type: 'word',
          content: word.surface,
          translation: word.vi,
          romaji: word.romaji,
          level: topic!.level,
          topicId: topic!.id,
          topicName: topic!.name,
          addedAt: DateTime.now(),
        );
        
        final success = await _favoritesService.addToFavorites(favoriteItem);
        if (success) {
          setState(() {
            _favoriteStatus[wordId] = true;
          });
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Đã thêm vào yêu thích')),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Đã có trong yêu thích')),
          );
        }
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Lỗi: $e')),
      );
    }
  }

  Future<void> _toggleSentenceFavorite(TopicSentence sentence) async {
    final sentenceId = '${topic!.id}_sentence_${sentence.jp.hashCode}';
    final isCurrentlyFavorite = _favoriteStatus[sentenceId] ?? false;
    
    try {
      if (isCurrentlyFavorite) {
        // Remove from favorites
        final success = await _favoritesService.removeFromFavorites(sentenceId);
        if (success) {
          setState(() {
            _favoriteStatus[sentenceId] = false;
          });
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Đã xóa khỏi yêu thích')),
          );
        }
      } else {
        // Add to favorites
        final favoriteItem = FavoriteItem(
          id: sentenceId,
          type: 'sentence',
          content: sentence.jp,
          translation: sentence.vi,
          romaji: sentence.romaji,
          level: topic!.level,
          topicId: topic!.id,
          topicName: topic!.name,
          addedAt: DateTime.now(),
        );
        
        final success = await _favoritesService.addToFavorites(favoriteItem);
        if (success) {
          setState(() {
            _favoriteStatus[sentenceId] = true;
          });
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Đã thêm vào yêu thích')),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Đã có trong yêu thích')),
          );
        }
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Lỗi: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (topic == null) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Đang tải...'),
        ),
        body: const Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: Text('${topic!.icon} ${topic!.name}'),
        backgroundColor: _getLevelColor(topic!.level),
        foregroundColor: Colors.white,
        elevation: 0,
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.white,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          tabs: const [
            Tab(text: 'Từ vựng', icon: Icon(Icons.book)),
            Tab(text: 'Câu mẫu', icon: Icon(Icons.chat_bubble_outline)),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildWordsTab(),
          _buildSentencesTab(),
        ],
      ),
    );
  }

  Widget _buildWordsTab() {
    final settings = context.watch<AppSettings>();
    
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: topic!.words.length,
      itemBuilder: (context, index) {
        final word = topic!.words[index];
        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        word.surface,
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF1F2937),
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: _getPosColor(word.pos).withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: _getPosColor(word.pos).withOpacity(0.3),
                        ),
                      ),
                      child: Text(
                        word.pos,
                        style: TextStyle(
                          color: _getPosColor(word.pos),
                          fontWeight: FontWeight.w600,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ],
                ),
                if (settings.showRomaji) ...[
                  const SizedBox(height: 4),
                  Text(
                    word.romaji,
                    style: const TextStyle(
                      fontSize: 16,
                      color: Color(0xFF6B7280),
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ],
                const SizedBox(height: 8),
                Text(
                  word.vi,
                  style: const TextStyle(
                    fontSize: 18,
                    color: Color(0xFF374151),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    ElevatedButton.icon(
                      onPressed: () => _playWordAudio(word),
                      icon: const Icon(Icons.volume_up, size: 18),
                      label: const Text('Phát âm'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _getLevelColor(topic!.level),
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    OutlinedButton.icon(
                      onPressed: () => _toggleWordFavorite(word),
                      icon: Icon(
                        _favoriteStatus['${topic!.id}_word_${word.surface}'] == true
                            ? Icons.favorite
                            : Icons.favorite_border,
                        size: 18,
                      ),
                      label: Text(
                        _favoriteStatus['${topic!.id}_word_${word.surface}'] == true
                            ? 'Đã yêu thích'
                            : 'Yêu thích',
                      ),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: _favoriteStatus['${topic!.id}_word_${word.surface}'] == true
                            ? Colors.red
                            : _getLevelColor(topic!.level),
                        side: BorderSide(
                          color: _favoriteStatus['${topic!.id}_word_${word.surface}'] == true
                              ? Colors.red
                              : _getLevelColor(topic!.level),
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildSentencesTab() {
    final settings = context.watch<AppSettings>();
    
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: topic!.sentences.length,
      itemBuilder: (context, index) {
        final sentence = topic!.sentences[index];
        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  sentence.jp,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1F2937),
                  ),
                ),
                if (settings.showRomaji) ...[
                  const SizedBox(height: 6),
                  Text(
                    sentence.romaji,
                    style: const TextStyle(
                      fontSize: 14,
                      color: Color(0xFF6B7280),
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ],
                const SizedBox(height: 8),
                Text(
                  sentence.vi,
                  style: const TextStyle(
                    fontSize: 16,
                    color: Color(0xFF374151),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    ElevatedButton.icon(
                      onPressed: () => _playSentenceAudio(sentence),
                      icon: const Icon(Icons.volume_up, size: 18),
                      label: const Text('Phát âm'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _getLevelColor(topic!.level),
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    OutlinedButton.icon(
                      onPressed: () => _toggleSentenceFavorite(sentence),
                      icon: Icon(
                        _favoriteStatus['${topic!.id}_sentence_${sentence.jp.hashCode}'] == true
                            ? Icons.favorite
                            : Icons.favorite_border,
                        size: 18,
                      ),
                      label: Text(
                        _favoriteStatus['${topic!.id}_sentence_${sentence.jp.hashCode}'] == true
                            ? 'Đã yêu thích'
                            : 'Yêu thích',
                      ),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: _favoriteStatus['${topic!.id}_sentence_${sentence.jp.hashCode}'] == true
                            ? Colors.red
                            : _getLevelColor(topic!.level),
                        side: BorderSide(
                          color: _favoriteStatus['${topic!.id}_sentence_${sentence.jp.hashCode}'] == true
                              ? Colors.red
                              : _getLevelColor(topic!.level),
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
