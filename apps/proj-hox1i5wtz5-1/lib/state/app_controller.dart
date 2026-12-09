import 'dart:async';
import 'dart:ui' show Locale;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart' show ThemeMode;

import '../models/article.dart';
import '../services/news_service.dart';
import '../ui/strings.dart' show AppStrings;

/// Holds all app state: language, theme, section, search query and the feed.
class AppController extends ChangeNotifier {
  AppController({NewsService? newsService}) : _news = newsService ?? NewsService() {
    refresh();
  }

  final NewsService _news;
  final Map<String, List<Article>> _cache = <String, List<Article>>{};
  Timer? _debounce;
  int _requestId = 0;
  String? _errorToken;

  /// Arabic is the default edition; it can be toggled from the app bar.
  bool arabic = true;
  ThemeMode themeMode = ThemeMode.system;
  NewsCategory category = NewsCategory.top;
  String query = '';

  List<Article> articles = <Article>[];
  bool loading = true;

  String? get errorToken => _errorToken;
  bool get hasError => _errorToken != null;
  Locale get locale => Locale(arabic ? 'ar' : 'en');
  AppStrings get strings => AppStrings(arabic);

  Future<void> refresh({bool force = false}) async {
    final key = '${arabic ? 'ar' : 'en'}|${category.name}|${query.trim().toLowerCase()}';
    final List<Article>? cached = force ? null : _cache[key];
    if (cached != null) {
      articles = cached;
      loading = false;
      _errorToken = null;
      notifyListeners();
      return;
    }

    final int requestId = ++_requestId;
    loading = true;
    _errorToken = null;
    notifyListeners();

    try {
      final List<Article> result =
          await _news.fetchNews(category: category, arabic: arabic, query: query);
      if (requestId != _requestId) return;
      _cache[key] = result;
      articles = result;
      loading = false;
      notifyListeners();
    } on NewsApiException catch (error) {
      if (requestId != _requestId) return;
      _errorToken = error.message;
      loading = false;
      notifyListeners();
    }
  }

  void setCategory(NewsCategory value) {
    if (value == category) return;
    category = value;
    notifyListeners();
    refresh();
  }

  void setLanguage({required bool arabic}) {
    if (arabic == this.arabic) return;
    this.arabic = arabic;
    notifyListeners();
    refresh();
  }

  void setThemeMode(ThemeMode mode) {
    if (mode == themeMode) return;
    themeMode = mode;
    notifyListeners();
  }

  /// Cycles system -> light -> dark -> system.
  void cycleThemeMode() {
    setThemeMode(switch (themeMode) {
      ThemeMode.system => ThemeMode.light,
      ThemeMode.light => ThemeMode.dark,
      ThemeMode.dark => ThemeMode.system,
    });
  }

  void setQuery(String value) {
    if (value == query) return;
    query = value;
    notifyListeners();
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 500), refresh);
  }

  void clearQuery() {
    _debounce?.cancel();
    if (query.isEmpty) return;
    query = '';
    notifyListeners();
    refresh();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }
}
