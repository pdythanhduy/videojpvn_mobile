import 'package:flutter/material.dart';
import '../models/topic_models.dart';
import '../models/topic_progress.dart';

class TopicCard extends StatefulWidget {
  final Topic topic;
  final TopicProgress? progress;
  final VoidCallback? onTap;
  final bool showProgress;

  const TopicCard({
    super.key,
    required this.topic,
    this.progress,
    this.onTap,
    this.showProgress = true,
  });

  @override
  State<TopicCard> createState() => _TopicCardState();
}

class _TopicCardState extends State<TopicCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _flipAnimation;
  bool _isFlipped = false;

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

  String _getTopicDescription(Topic topic) {
    if (topic.id.contains('greetings')) {
      return 'Mẫu câu chào hỏi cơ bản';
    } else if (topic.id.contains('family')) {
      return 'Từ vựng về thành viên trong gia đình';
    } else if (topic.id.contains('food')) {
      return 'Từ vựng về đồ ăn và thức uống';
    } else if (topic.id.contains('work')) {
      return 'Từ vựng về công việc và nghề nghiệp';
    } else if (topic.id.contains('travel')) {
      return 'Từ vựng về du lịch và giao thông';
    } else if (topic.level == 'N1') {
      return 'Chủ đề nâng cao cho trình độ N1';
    } else if (topic.level == 'N2') {
      return 'Chủ đề trung cấp cho trình độ N2';
    } else if (topic.level == 'N3') {
      return 'Chủ đề trung cấp cho trình độ N3';
    } else if (topic.level == 'N4') {
      return 'Chủ đề sơ cấp cho trình độ N4';
    } else {
      return 'Chủ đề cơ bản cho trình độ N5';
    }
  }

  @override
  Widget build(BuildContext context) {
    final levelColor = _getLevelColor(widget.topic.level);
    final isCompleted = widget.progress?.isCompleted ?? false;
    final progress = widget.progress?.wordProgress ?? 0.0;

    return GestureDetector(
      onTap: widget.onTap ?? _flipCard,
      child: AnimatedBuilder(
        animation: _flipAnimation,
        builder: (context, child) {
          final isShowingFront = _flipAnimation.value < 0.5;
          return Transform(
            alignment: Alignment.center,
            transform: Matrix4.identity()
              ..setEntry(3, 2, 0.001)
              ..rotateY(_flipAnimation.value * 3.14159),
            child: isShowingFront ? _buildFrontCard(levelColor, isCompleted, progress) : _buildBackCard(levelColor),
          );
        },
      ),
    );
  }

  Widget _buildFrontCard(Color levelColor, bool isCompleted, double progress) {
    return Container(
      decoration: BoxDecoration(
        color: isCompleted ? levelColor.withOpacity(0.1) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isCompleted ? levelColor : levelColor.withOpacity(0.3),
          width: isCompleted ? 3 : 2,
        ),
        boxShadow: [
          BoxShadow(
            color: isCompleted 
                ? levelColor.withOpacity(0.2)
                : Colors.black.withOpacity(0.1),
            blurRadius: isCompleted ? 15 : 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Stack(
        children: [
          // Completion Badge
          if (isCompleted)
            Positioned(
              top: 8,
              right: 8,
              child: Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: levelColor,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.check,
                  color: Colors.white,
                  size: 16,
                ),
              ),
            ),

          // Progress indicator
          if (widget.showProgress && widget.progress != null)
            Positioned(
              top: 8,
              left: 8,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                constraints: const BoxConstraints(minWidth: 44, maxWidth: 64),
                decoration: BoxDecoration(
                  color: levelColor.withOpacity(0.9),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    '${widget.progress!.completedWords}/${widget.progress!.totalWords}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ),

          // Card Content
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Icon
                Text(
                  widget.topic.icon,
                  style: const TextStyle(fontSize: 40),
                ),
                const SizedBox(height: 12),

                // Title
                Text(
                  widget.topic.name,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1F2937),
                  ),
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 8),

                // Level Badge
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                    decoration: BoxDecoration(
                      color: levelColor,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      widget.topic.level,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 8),

                // Description
                LayoutBuilder(
                  builder: (context, constraints) {
                    return ConstrainedBox(
                      constraints: BoxConstraints(
                        maxWidth: constraints.maxWidth,
                      ),
                      child: Text(
                        _getTopicDescription(widget.topic),
                        style: const TextStyle(
                          fontSize: 12,
                          color: Color(0xFF6B7280),
                        ),
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    );
                  },
                ),

                // Progress Bar
                if (widget.showProgress && widget.progress != null) ...[
                  const SizedBox(height: 12),
                  LinearProgressIndicator(
                    value: progress,
                    backgroundColor: levelColor.withOpacity(0.2),
                    valueColor: AlwaysStoppedAnimation<Color>(levelColor),
                    borderRadius: BorderRadius.circular(4),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBackCard(Color levelColor) {
    // Show example word from the topic
    final exampleWord = widget.topic.words.isNotEmpty ? widget.topic.words.first : null;
    
    return Container(
      decoration: BoxDecoration(
        color: levelColor.withOpacity(0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: levelColor,
          width: 2,
        ),
        boxShadow: [
          BoxShadow(
            color: levelColor.withOpacity(0.2),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (exampleWord != null) ...[
              Text(
                exampleWord.surface,
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1F2937),
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                exampleWord.romaji,
                style: const TextStyle(
                  fontSize: 14,
                  color: Color(0xFF6B7280),
                  fontStyle: FontStyle.italic,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                exampleWord.vi,
                style: const TextStyle(
                  fontSize: 16,
                  color: Color(0xFF374151),
                ),
                textAlign: TextAlign.center,
              ),
            ] else ...[
              const Icon(
                Icons.touch_app,
                size: 40,
                color: Color(0xFF6B7280),
              ),
              const SizedBox(height: 8),
              const Text(
                'Tap để xem chi tiết',
                style: TextStyle(
                  fontSize: 14,
                  color: Color(0xFF6B7280),
                ),
                textAlign: TextAlign.center,
              ),
            ],
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: levelColor,
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Text(
                'Ví dụ',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
