import 'dart:convert';

/// Represents a single timed token inside a subtitle line for karaoke-style highlighting
class TimedToken {
  final String text; // token surface form (kanji/kana or romaji)
  final double start; // seconds from start of audio
  final double end; // seconds from start of audio

  const TimedToken({required this.text, required this.start, required this.end});

  factory TimedToken.fromJson(Map<String, dynamic> json) => TimedToken(
        text: json['text'] as String,
        start: (json['start'] as num).toDouble(),
        end: (json['end'] as num).toDouble(),
      );

  Map<String, dynamic> toJson() => {
        'text': text,
        'start': start,
        'end': end,
      };
}

/// Represents a line in the subtitle (JP with translations and optional tokens)
class SubtitleLine {
  final int index;
  final double start; // seconds
  final double end; // seconds
  final String jp; // Japanese text (kanji + kana)
  final String vi; // Vietnamese translation
  final String en; // English translation
  final String? furigana; // optional furigana markup (e.g., ruby-like)
  final List<TimedToken> tokens; // optional tokens for karaoke highlighting

  const SubtitleLine({
    required this.index,
    required this.start,
    required this.end,
    required this.jp,
    required this.vi,
    required this.en,
    this.furigana,
    this.tokens = const [],
  });

  factory SubtitleLine.fromJson(Map<String, dynamic> json) => SubtitleLine(
        index: json['index'] as int,
        start: (json['start'] as num).toDouble(),
        end: (json['end'] as num).toDouble(),
        jp: json['jp'] as String,
        vi: json['vi'] as String,
        en: json['en'] as String,
        furigana: json['furigana'] as String?,
        tokens: (json['tokens'] as List<dynamic>? ?? [])
            .map((e) => TimedToken.fromJson(e as Map<String, dynamic>))
            .toList(),
      );

  Map<String, dynamic> toJson() => {
        'index': index,
        'start': start,
        'end': end,
        'jp': jp,
        'vi': vi,
        'en': en,
        if (furigana != null) 'furigana': furigana,
        if (tokens.isNotEmpty) 'tokens': tokens.map((e) => e.toJson()).toList(),
      };
}

/// Represents a conversation composed of multiple subtitle lines
class Conversation {
  final String id;
  final String title;
  final String languagePair; // e.g., "JP-VI" or "JP-EN"
  final List<SubtitleLine> lines;

  const Conversation({
    required this.id,
    required this.title,
    required this.languagePair,
    required this.lines,
  });

  factory Conversation.fromJson(Map<String, dynamic> json) => Conversation(
        id: json['id'] as String,
        title: json['title'] as String,
        languagePair: json['languagePair'] as String,
        lines: (json['lines'] as List<dynamic>)
            .map((e) => SubtitleLine.fromJson(e as Map<String, dynamic>))
            .toList(),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'languagePair': languagePair,
        'lines': lines.map((e) => e.toJson()).toList(),
      };

  static Conversation fromJsonString(String content) =>
      Conversation.fromJson(json.decode(content) as Map<String, dynamic>);
}


