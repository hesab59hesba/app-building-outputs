import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:newsy/main.dart';
import 'package:newsy/models/article.dart';
import 'package:newsy/services/news_service.dart';

class _FakeNewsService extends NewsService {
  @override
  Future<List<Article>> fetchNews({
    required NewsCategory category,
    required bool arabic,
    String query = '',
    int limit = 60,
  }) async {
    return <Article>[
      Article(
        title: 'Sample headline',
        url: 'https://example.com/newsy-story',
        imageUrl: '',
        domain: 'example.com',
        language: 'English',
        sourceCountry: 'United States',
        publishedAt: DateTime.utc(2026, 12, 9, 6),
      ),
    ];
  }
}

void main() {
  testWidgets('Newsy renders the news feed with a fetched headline',
      (WidgetTester tester) async {
    await tester.pumpWidget(NewsyApp(newsService: _FakeNewsService()));
    await tester.pumpAndSettle();

    expect(find.byType(MaterialApp), findsOneWidget);
    expect(find.text('Sample headline'), findsOneWidget);
  });
}
