class TopicProgress {
  final String topicId;
  final int completedWords;
  final int totalWords;
  final int completedSentences;
  final int totalSentences;
  final bool isCompleted;
  final double listeningProgress;

  TopicProgress({
    required this.topicId,
    required this.completedWords,
    required this.totalWords,
    required this.completedSentences,
    required this.totalSentences,
    required this.isCompleted,
    required this.listeningProgress,
  });

  double get wordProgress => totalWords > 0 ? completedWords / totalWords : 0.0;
  double get sentenceProgress => totalSentences > 0 ? completedSentences / totalSentences : 0.0;

  TopicProgress copyWith({
    String? topicId,
    int? completedWords,
    int? totalWords,
    int? completedSentences,
    int? totalSentences,
    bool? isCompleted,
    double? listeningProgress,
  }) {
    return TopicProgress(
      topicId: topicId ?? this.topicId,
      completedWords: completedWords ?? this.completedWords,
      totalWords: totalWords ?? this.totalWords,
      completedSentences: completedSentences ?? this.completedSentences,
      totalSentences: totalSentences ?? this.totalSentences,
      isCompleted: isCompleted ?? this.isCompleted,
      listeningProgress: listeningProgress ?? this.listeningProgress,
    );
  }
}
