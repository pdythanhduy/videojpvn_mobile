import 'dart:convert';

class TopicWord {
  final String surface;
  final String romaji;
  final String vi;
  final String pos;
  final String audio;

  TopicWord({
    required this.surface,
    required this.romaji,
    required this.vi,
    required this.pos,
    required this.audio,
  });

  factory TopicWord.fromJson(Map<String, dynamic> j) => TopicWord(
        surface: j['surface'] as String,
        romaji: j['romaji'] as String,
        vi: j['vi'] as String,
        pos: j['pos'] as String,
        audio: j['audio'] as String? ?? '',
      );
}

class TopicSentence {
  final String jp;
  final String romaji;
  final String vi;
  final String audio;

  TopicSentence({
    required this.jp,
    required this.romaji,
    required this.vi,
    required this.audio,
  });

  factory TopicSentence.fromJson(Map<String, dynamic> j) => TopicSentence(
        jp: j['jp'] as String,
        romaji: j['romaji'] as String,
        vi: j['vi'] as String,
        audio: j['audio'] as String? ?? '',
      );
}

class Topic {
  final String id;
  final String name;
  final String level;
  final String icon;
  final List<TopicWord> words;
  final List<TopicSentence> sentences;

  Topic({
    required this.id,
    required this.name,
    required this.level,
    required this.icon,
    required this.words,
    required this.sentences,
  });

  factory Topic.fromJson(Map<String, dynamic> j) => Topic(
        id: j['id'] as String,
        name: j['name'] as String,
        level: j['level'] as String,
        icon: j['icon'] as String,
        words: (j['words'] as List).map((e) => TopicWord.fromJson(e)).toList(),
        sentences: (j['sentences'] as List).map((e) => TopicSentence.fromJson(e)).toList(),
      );
}

class TopicsData {
  final List<Topic> topics;

  TopicsData(this.topics);

  factory TopicsData.fromJsonString(String s) {
    final map = json.decode(s) as Map<String, dynamic>;
    final topics = (map['topics'] as List).map((e) => Topic.fromJson(e)).toList();
    return TopicsData(topics);
  }
}


