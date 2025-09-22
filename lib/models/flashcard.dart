/// Flashcard model generated from subtitles
class Flashcard {
  final int? id; // for SQLite primary key
  final String conversationId;
  final int lineIndex; // which subtitle line this card came from
  final String jp; // Japanese term or phrase
  final String? furigana; // optional
  final String vi; // Vietnamese meaning
  final String en; // English meaning
  final String? romaji; // optional romaji
  final bool learned; // whether user marked as learned

  const Flashcard({
    this.id,
    required this.conversationId,
    required this.lineIndex,
    required this.jp,
    required this.vi,
    required this.en,
    this.furigana,
    this.romaji,
    this.learned = false,
  });

  Flashcard copyWith({
    int? id,
    String? conversationId,
    int? lineIndex,
    String? jp,
    String? vi,
    String? en,
    String? furigana,
    String? romaji,
    bool? learned,
  }) {
    return Flashcard(
      id: id ?? this.id,
      conversationId: conversationId ?? this.conversationId,
      lineIndex: lineIndex ?? this.lineIndex,
      jp: jp ?? this.jp,
      vi: vi ?? this.vi,
      en: en ?? this.en,
      furigana: furigana ?? this.furigana,
      romaji: romaji ?? this.romaji,
      learned: learned ?? this.learned,
    );
  }

  factory Flashcard.fromMap(Map<String, dynamic> map) {
    return Flashcard(
      id: map['id'] as int?,
      conversationId: map['conversationId'] as String,
      lineIndex: map['lineIndex'] as int,
      jp: map['jp'] as String,
      vi: map['vi'] as String,
      en: map['en'] as String,
      furigana: map['furigana'] as String?,
      romaji: map['romaji'] as String?,
      learned: (map['learned'] as int? ?? 0) == 1,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'conversationId': conversationId,
      'lineIndex': lineIndex,
      'jp': jp,
      'vi': vi,
      'en': en,
      if (furigana != null) 'furigana': furigana,
      if (romaji != null) 'romaji': romaji,
      'learned': learned ? 1 : 0,
    };
  }
}


