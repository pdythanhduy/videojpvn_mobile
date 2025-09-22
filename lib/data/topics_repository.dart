import 'dart:convert';
import 'package:flutter/services.dart' show rootBundle;
import 'package:http/http.dart' as http;
import '../models/topic_models.dart';

class TopicsRepository {
  // Optional: point this to your CDN/static hosting (e.g. GitHub Pages, Cloudflare Pages)
  // Example: const String baseUrl = 'https://your-domain.com/topics';
  static const String baseUrl = '';

  Future<List<Topic>> loadIndex() async {
    String content;
    if (baseUrl.isNotEmpty) {
      try {
        final resp = await http
            .get(Uri.parse('$baseUrl/index.json'))
            .timeout(const Duration(seconds: 5));
        if (resp.statusCode == 200) {
          content = resp.body;
        } else {
          throw Exception('HTTP ${resp.statusCode}');
        }
      } catch (_) {
        content = await rootBundle.loadString('assets/data/topics/index.json');
      }
    } else {
      content = await rootBundle.loadString('assets/data/topics/index.json');
    }
    final map = json.decode(content) as Map<String, dynamic>;
    final list = (map['topics'] as List).cast<Map<String, dynamic>>();
    return list
        .map((m) => Topic(
              id: m['id'] as String,
              name: m['name'] as String,
              level: m['level'] as String,
              icon: m['icon'] as String,
              words: const [],
              sentences: const [],
            ))
        .toList();
  }

  Future<Topic> loadTopicById(String id) async {
    String content;
    if (baseUrl.isNotEmpty) {
      try {
        final resp = await http
            .get(Uri.parse('$baseUrl/$id.json'))
            .timeout(const Duration(seconds: 5));
        if (resp.statusCode == 200) {
          content = resp.body;
        } else {
          throw Exception('HTTP ${resp.statusCode}');
        }
      } catch (_) {
        content = await rootBundle.loadString('assets/data/topics/$id.json');
      }
    } else {
      content = await rootBundle.loadString('assets/data/topics/$id.json');
    }
    return Topic.fromJson(json.decode(content) as Map<String, dynamic>);
  }
}


