import 'package:flutter/material.dart';
import '../models/topic_models.dart';
import '../models/topic_progress.dart';

class ListeningItem extends StatefulWidget {
  final Topic topic;
  final TopicProgress? progress;
  final VoidCallback? onPlay;
  final bool isPlaying;
  final bool isCompleted;

  const ListeningItem({
    super.key,
    required this.topic,
    this.progress,
    this.onPlay,
    this.isPlaying = false,
    this.isCompleted = false,
  });

  @override
  State<ListeningItem> createState() => _ListeningItemState();
}

class _ListeningItemState extends State<ListeningItem>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    );
    _pulseAnimation = Tween<double>(
      begin: 1.0,
      end: 1.1,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    ));

    if (widget.isPlaying) {
      _animationController.repeat(reverse: true);
    }
  }

  @override
  void didUpdateWidget(ListeningItem oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isPlaying && !oldWidget.isPlaying) {
      _animationController.repeat(reverse: true);
    } else if (!widget.isPlaying && oldWidget.isPlaying) {
      _animationController.stop();
      _animationController.reset();
    }
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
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
    final progress = widget.progress?.listeningProgress ?? 0.0;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: widget.isCompleted ? levelColor.withOpacity(0.1) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: widget.isCompleted ? levelColor : levelColor.withOpacity(0.2),
          width: widget.isCompleted ? 2 : 1,
        ),
        boxShadow: [
          BoxShadow(
            color: widget.isCompleted 
                ? levelColor.withOpacity(0.2)
                : Colors.black.withOpacity(0.05),
            blurRadius: widget.isCompleted ? 10 : 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: widget.onPlay,
          borderRadius: BorderRadius.circular(16),
          child: Stack(
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    // Icon with animation
                    AnimatedBuilder(
                      animation: _pulseAnimation,
                      builder: (context, child) {
                        return Transform.scale(
                          scale: widget.isPlaying ? _pulseAnimation.value : 1.0,
                          child: Container(
                            width: 60,
                            height: 60,
                            decoration: BoxDecoration(
                              color: levelColor.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: levelColor.withOpacity(0.3),
                                width: 1,
                              ),
                            ),
                            child: Center(
                              child: Text(
                                widget.topic.icon,
                                style: const TextStyle(fontSize: 28),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                    const SizedBox(width: 16),

                    // Content
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Title and Level Badge
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  widget.topic.name,
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFF1F2937),
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                decoration: BoxDecoration(
                                  color: levelColor,
                                  borderRadius: BorderRadius.circular(8),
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
                            ],
                          ),
                          const SizedBox(height: 4),

                          // Description
                          Text(
                            _getTopicDescription(widget.topic),
                            style: const TextStyle(
                              fontSize: 14,
                              color: Color(0xFF6B7280),
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 8),

                          // Progress Bar
                          Row(
                            children: [
                              Expanded(
                                child: LinearProgressIndicator(
                                  value: progress,
                                  backgroundColor: levelColor.withOpacity(0.2),
                                  valueColor: AlwaysStoppedAnimation<Color>(levelColor),
                                  borderRadius: BorderRadius.circular(4),
                                  minHeight: 6,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                '${(progress * 100).round()}%',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: levelColor,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 16),

                    // Play/Stop Button
                    AnimatedBuilder(
                      animation: _pulseAnimation,
                      builder: (context, child) {
                        return Transform.scale(
                          scale: widget.isPlaying ? _pulseAnimation.value : 1.0,
                          child: Container(
                            width: 48,
                            height: 48,
                            decoration: BoxDecoration(
                              color: widget.isPlaying ? Colors.red : levelColor,
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color: (widget.isPlaying ? Colors.red : levelColor).withOpacity(0.3),
                                  blurRadius: 8,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            child: IconButton(
                              onPressed: widget.onPlay,
                              icon: Icon(
                                widget.isPlaying ? Icons.stop : Icons.play_arrow,
                                color: Colors.white,
                                size: 24,
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),

              // Completion Badge
              if (widget.isCompleted)
                Positioned(
                  top: 8,
                  right: 8,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: Colors.green,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.check,
                      color: Colors.white,
                      size: 16,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
