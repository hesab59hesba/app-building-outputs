import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/article.dart';

/// The editorial sections offered in the app.
enum NewsCategory { top, world, business, technology, sports, science, health }

/// Error raised when the news feed cannot be retrieved.
///
/// [message] is a stable token the UI maps to localized copy:
/// `network`, `timeout`, `blocked`, `response`.
class NewsApiException implements Exception {
  const NewsApiException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Fetches live headlines from the free GDELT DOC 2.0 API (https only).
///
/// GDELT monitors news in 100+ languages and needs no API key, which makes it
/// a good free backbone for both the Arabic and English editions.
class NewsService {
  NewsService({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  static const String _host = 'api.gdeltproject.org';

  Future<List<Article>> fetchNews({
    required NewsCategory category,
    required bool arabic,
    String query = '',
    int limit = 60,
  }) async {
    final language = arabic ? 'arabic' : 'english';
    final topic = query.trim().isEmpty ? _topicKeywords(category, arabic) : query.trim();
    final uri = Uri.https(_host, '/api/v2/doc/doc', <String, String>{
      'query': '($topic) sourcelang:$language',
      'mode': 'artlist',
      'format': 'json',
      'maxrecords': '$limit',
      'timespan': '1d',
      'sort': 'datedesc',
    });

    final http.Response response;
    try {
      response = await _client.get(uri).timeout(const Duration(seconds: 20));
    } on TimeoutException {
      throw const NewsApiException('timeout');
    } catch (_) {
      throw const NewsApiException('network');
    }

    if (response.statusCode == 429 || response.statusCode == 403) {
      throw const NewsApiException('blocked');
    }
    if (response.statusCode != 200) {
      throw const NewsApiException('response');
    }
    return _parseArticles(response.body, limit);
  }

  List<Article> _parseArticles(String body, int limit) {
    final Object? decoded;
    try {
      decoded = jsonDecode(body);
    } on FormatException {
      throw const NewsApiException('response');
    }
    if (decoded is! Map<String, dynamic>) {
      throw const NewsApiException('response');
    }
    final Object? rawArticles = decoded['articles'];
    if (rawArticles is! List) return const <Article>[];

    final articles = <Article>[];
    final seenUrls = <String>{};
    for (final Object? raw in rawArticles) {
      if (raw is! Map<String, dynamic>) continue;
      final title = (raw['title'] as String?)?.trim() ?? '';
      final url = (raw['url'] as String?)?.trim() ?? '';
      if (title.isEmpty || url.isEmpty || !url.startsWith('https://')) continue;
      if (!seenUrls.add(url)) continue;
      articles.add(
        Article(
          title: title,
          url: url,
          imageUrl: _httpsImageUrl(raw['socialimage'] as String?),
          domain: (raw['domain'] as String?)?.trim() ?? '',
          language: (raw['language'] as String?)?.trim() ?? '',
          sourceCountry: (raw['sourcecountry'] as String?)?.trim() ?? '',
          publishedAt: _parseSeenDate(raw['seendate'] as String?),
        ),
      );
      if (articles.length >= limit) break;
    }
    return articles;
  }

  String _httpsImageUrl(String? value) {
    final String trimmed = value?.trim() ?? '';
    if (trimmed.startsWith('https://')) return trimmed;
    if (trimmed.startsWith('http://')) return trimmed.replaceFirst('http://', 'https://');
    return '';
  }

  DateTime _parseSeenDate(String? value) {
    final String s = value?.trim() ?? '';
    if (s.length >= 13) {
      try {
        return DateTime.utc(
          int.parse(s.substring(0, 4)),
          int.parse(s.substring(4, 6)),
          int.parse(s.substring(6, 8)),
          int.parse(s.substring(9, 11)),
          int.parse(s.substring(11, 13)),
        );
      } on FormatException {
        return DateTime.now().toUtc();
      }
    }
    return DateTime.now().toUtc();
  }

  /// GDELT is keyword driven, so every section maps to a set of topic words.
  /// `OR` must be uppercase for the API to treat it as a boolean operator.
  String _topicKeywords(NewsCategory category, bool arabic) {
    if (arabic) {
      return switch (category) {
        NewsCategory.top => 'أخبار OR عاجل OR العالم OR عربية',
        NewsCategory.world => 'العالم OR دولي OR دولية OR أمم',
        NewsCategory.business => 'اقتصاد OR أعمال OR أسواق OR بورصة',
        NewsCategory.technology => 'تقنية OR تكنولوجيا OR ذكاء اصطناعي',
        NewsCategory.sports => 'رياضة OR كرة OR مباراة OR بطولة',
        NewsCategory.science => 'علوم OR فضاء OR مناخ OR أبحاث',
        NewsCategory.health => 'صحة OR طب OR أمراض OR علاج',
      };
    }
    return switch (category) {
      NewsCategory.top => 'breaking OR latest OR headlines OR world',
      NewsCategory.world => 'world OR international OR global OR diplomacy',
      NewsCategory.business => 'business OR economy OR markets OR finance',
      NewsCategory.technology => 'technology OR tech OR AI OR software',
      NewsCategory.sports => 'sports OR football OR soccer OR tournament',
      NewsCategory.science => 'science OR space OR research OR climate',
      NewsCategory.health => 'health OR medicine OR disease OR wellness',
    };
  }
}
