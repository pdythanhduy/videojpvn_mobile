import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:provider/provider.dart';
import '../models/topic_models.dart';
import '../state/app_settings.dart';
import '../services/config.dart';
import '../services/tts_player.dart';

class FlashcardDeckPage extends StatefulWidget {
  final Topic topic;
  final Function(int)? onProgressUpdate;
  
  const FlashcardDeckPage({
    super.key, 
    required this.topic,
    this.onProgressUpdate,
  });

  @override
  State<FlashcardDeckPage> createState() => _FlashcardDeckPageState();
}

class _FlashcardDeckPageState extends State<FlashcardDeckPage>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _flipAnimation;
  int index = 0;
  bool _isFlipped = false;
  final Set<int> _completedWords = {};
  final AudioPlayer _player = AudioPlayer();
  TtsPlayer? _tts;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );
    _flipAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    ));
  }

  @override
  void dispose() {
    _animationController.dispose();
    _player.dispose();
    super.dispose();
  }

  void _flipCard() {
    if (_isFlipped) {
      _animationController.reverse();
    } else {
      _animationController.forward();
    }
    setState(() {
      _isFlipped = !_isFlipped;
    });
  }

  void _prev() {
    setState(() {
      index = (index - 1 + widget.topic.words.length) % widget.topic.words.length;
      _isFlipped = false;
      _animationController.reset();
    });
  }

  void _next() {
    setState(() {
      index = (index + 1) % widget.topic.words.length;
      _isFlipped = false;
      _animationController.reset();
    });
  }

  void _markAsCompleted() {
    setState(() {
      _completedWords.add(index);
      widget.onProgressUpdate?.call(_completedWords.length);
    });
  }

  Future<void> _playAudio() async {
    try {
      final settings = context.read<AppSettings>();
      final word = widget.topic.words[index];
      
      // Show loading indicator
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Đang phát âm thanh...'),
          duration: Duration(seconds: 1),
        ),
      );
      
      if (kIsWeb) {
        // Prefer proxy on web
        if (kProxyTtsUrl.isNotEmpty) {
          final url = Uri.parse(kProxyTtsUrl).replace(queryParameters: {
            'text': word.surface,
            'voiceName': settings.voiceName,
            'rate': settings.speed.toString(),
          }).toString();
          await _player.stop();
          await _player.setPlaybackRate(settings.speed);
          await _player.play(UrlSource(url));
        } else if (kAzureTtsKey.isNotEmpty) {
          _tts ??= TtsPlayer(
            player: _player,
            endpoint: kAzureTtsEndpoint,
            subscriptionKey: kAzureTtsKey,
            region: kAzureTtsRegion,
          );
          await _tts!.speak(text: word.surface, voiceName: settings.voiceName, rate: settings.speed);
        }
      } else {
        // Use local audio file for mobile
        if (kProxyTtsUrl.isEmpty && word.audio.isNotEmpty) {
          await _player.stop();
          await _player.setPlaybackRate(settings.speed);
          await _player.play(UrlSource(word.audio));
        } else {
          // Prefer proxy if provided; else fallback Azure
          if (kProxyTtsUrl.isNotEmpty) {
            final url = Uri.parse(kProxyTtsUrl).replace(queryParameters: {
              'text': word.surface,
              'voiceName': settings.voiceName,
              'rate': settings.speed.toString(),
            }).toString();
            await _player.stop();
            await _player.setPlaybackRate(settings.speed);
            await _player.play(UrlSource(url));
          } else if (kAzureTtsKey.isNotEmpty) {
            _tts ??= TtsPlayer(
              player: _player,
              endpoint: kAzureTtsEndpoint,
              subscriptionKey: kAzureTtsKey,
              region: kAzureTtsRegion,
            );
            await _tts!.speak(text: word.surface, voiceName: settings.voiceName, rate: settings.speed);
          }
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

  @override
  Widget build(BuildContext context) {
    final word = widget.topic.words[index];
    final levelColor = _getLevelColor(widget.topic.level);
    final isCompleted = _completedWords.contains(index);
    final progress = _completedWords.length / widget.topic.words.length;

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: Text('${widget.topic.icon} ${widget.topic.name}'),
        backgroundColor: levelColor,
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 16),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            constraints: const BoxConstraints(minWidth: 56, maxWidth: 72),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                '${_completedWords.length}/${widget.topic.words.length}',
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          // Progress Bar
          Container(
            height: 6,
            margin: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: levelColor.withOpacity(0.2),
              borderRadius: BorderRadius.circular(3),
            ),
            child: FractionallySizedBox(
              alignment: Alignment.centerLeft,
              widthFactor: progress,
              child: Container(
                decoration: BoxDecoration(
                  color: levelColor,
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
            ),
          ),

          // Flashcard
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: GestureDetector(
                onTap: _flipCard,
                child: AnimatedBuilder(
                  animation: _flipAnimation,
                  builder: (context, child) {
                    final isShowingFront = _flipAnimation.value < 0.5;
                    return Transform(
                      alignment: Alignment.center,
                      transform: Matrix4.identity()
                        ..setEntry(3, 2, 0.001)
                        ..rotateY(_flipAnimation.value * 3.14159),
                      child: isShowingFront 
                          ? _buildFrontCard(word, levelColor, isCompleted)
                          : _buildBackCard(word, levelColor),
                    );
                  },
                ),
              ),
            ),
          ),

          // Controls
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                // Action Buttons
                Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  alignment: WrapAlignment.center,
                  children: [
                    OutlinedButton.icon(
                      onPressed: _prev,
                      icon: const Icon(Icons.navigate_before),
                      label: const Text('Trước'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: levelColor,
                        side: BorderSide(color: levelColor),
                      ),
                    ),
                    ElevatedButton.icon(
                      onPressed: _playAudio,
                      icon: const Icon(Icons.volume_up),
                      label: const Text('Phát âm'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blue,
                        foregroundColor: Colors.white,
                      ),
                    ),
                    ElevatedButton.icon(
                      onPressed: _markAsCompleted,
                      icon: Icon(isCompleted ? Icons.check : Icons.check_circle_outline),
                      label: Text(isCompleted ? 'Đã học' : 'Đánh dấu'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: isCompleted ? Colors.green : levelColor,
                        foregroundColor: Colors.white,
                      ),
                    ),
                    OutlinedButton.icon(
                      onPressed: _next,
                      icon: const Icon(Icons.navigate_next),
                      label: const Text('Tiếp'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: levelColor,
                        side: BorderSide(color: levelColor),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                
                // Progress Info
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: levelColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: levelColor.withOpacity(0.3)),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _buildStatItem(
                        icon: Icons.book,
                        count: widget.topic.words.length,
                        label: 'Tổng từ',
                        color: levelColor,
                      ),
                      _buildStatItem(
                        icon: Icons.check_circle,
                        count: _completedWords.length,
                        label: 'Đã học',
                        color: Colors.green,
                      ),
                      _buildStatItem(
                        icon: Icons.trending_up,
                        count: (progress * 100).round(),
                        label: '% Hoàn thành',
                        color: levelColor,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFrontCard(TopicWord word, Color levelColor, bool isCompleted) {
    return Container(
      decoration: BoxDecoration(
        color: isCompleted ? levelColor.withOpacity(0.1) : Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isCompleted ? levelColor : levelColor.withOpacity(0.3),
          width: isCompleted ? 3 : 2,
        ),
        boxShadow: [
          BoxShadow(
            color: isCompleted 
                ? levelColor.withOpacity(0.3)
                : Colors.black.withOpacity(0.1),
            blurRadius: isCompleted ? 20 : 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Stack(
        children: [
          // Completion Badge
          if (isCompleted)
            Positioned(
              top: 16,
              right: 16,
              child: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.green,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.check,
                  color: Colors.white,
                  size: 20,
                ),
              ),
            ),

          // Card Content
          Center(
            child: Padding(
              padding: const EdgeInsets.all(32),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    word.surface,
                    style: const TextStyle(
                      fontSize: 36,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1F2937),
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Tap để xem nghĩa',
                    style: TextStyle(
                      fontSize: 16,
                      color: levelColor,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBackCard(TopicWord word, Color levelColor) {
    return Transform(
      alignment: Alignment.center,
      transform: Matrix4.identity()..rotateY(3.14159), // Flip back to normal
      child: Container(
        decoration: BoxDecoration(
          color: levelColor.withOpacity(0.1),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: levelColor,
            width: 2,
          ),
          boxShadow: [
            BoxShadow(
              color: levelColor.withOpacity(0.2),
              blurRadius: 10,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  word.romaji,
                  style: const TextStyle(
                    fontSize: 20,
                    color: Color(0xFF6B7280),
                    fontStyle: FontStyle.italic,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                Text(
                  word.vi,
                  style: const TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1F2937),
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: levelColor,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    word.pos,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStatItem({
    required IconData icon,
    required int count,
    required String label,
    required Color color,
  }) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: color, size: 20),
        const SizedBox(height: 4),
        Text(
          count.toString(),
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: color.withOpacity(0.7),
          ),
        ),
      ],
    );
  }
}
