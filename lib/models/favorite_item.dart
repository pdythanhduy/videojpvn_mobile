class FavoriteItem {
  final String id;
  final String type; // 'word' or 'sentence'
  final String content;
  final String translation;
  final String romaji;
  final String level;
  final String topicId;
  final String topicName;
  final DateTime addedAt;

  FavoriteItem({
    required this.id,
    required this.type,
    required this.content,
    required this.translation,
    required this.romaji,
    required this.level,
    required this.topicId,
    required this.topicName,
    required this.addedAt,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'type': type,
      'content': content,
      'translation': translation,
      'romaji': romaji,
      'level': level,
      'topicId': topicId,
      'topicName': topicName,
      'addedAt': addedAt.toIso8601String(),
    };
  }

  factory FavoriteItem.fromJson(Map<String, dynamic> json) {
    return FavoriteItem(
      id: json['id'],
      type: json['type'],
      content: json['content'],
      translation: json['translation'],
      romaji: json['romaji'],
      level: json['level'],
      topicId: json['topicId'],
      topicName: json['topicName'],
      addedAt: DateTime.parse(json['addedAt']),
    );
  }

  FavoriteItem copyWith({
    String? id,
    String? type,
    String? content,
    String? translation,
    String? romaji,
    String? level,
    String? topicId,
    String? topicName,
    DateTime? addedAt,
  }) {
    return FavoriteItem(
      id: id ?? this.id,
      type: type ?? this.type,
      content: content ?? this.content,
      translation: translation ?? this.translation,
      romaji: romaji ?? this.romaji,
      level: level ?? this.level,
      topicId: topicId ?? this.topicId,
      topicName: topicName ?? this.topicName,
      addedAt: addedAt ?? this.addedAt,
    );
  }
}
