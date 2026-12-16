import 'dart:async';

import 'package:flutter/material.dart';

import '../models/article.dart';
import '../theme/app_theme.dart';

class AppState extends ChangeNotifier {
  AppState() {
    _timer = Timer(const Duration(milliseconds: 700), () {
      _loading = false;
      notifyListeners();
    });
  }

  Timer? _timer;

  bool _loading = true;
  bool _refreshing = false;
  String? _error;
  ThemeMode _themeMode = ThemeMode.system;
  double _readerScale = AppTheme.readerDefaultScale;

  final Set<String> _selectedTopics = {...SampleDigest.topics};
  final Set<String> _savedIds = <String>{};
  final Set<String> _readIds = <String>{};

  bool get loading => _loading;
  bool get refreshing => _refreshing;
  String? get error => _error;
  ThemeMode get themeMode => _themeMode;
  double get readerScale => _readerScale;
  Set<String> get selectedTopics => Set.unmodifiable(_selectedTopics);
  int get savedCount => _savedIds.length;
  int get readCount => _readIds.length;

  bool get allTopicsSelected =>
      _selectedTopics.length == SampleDigest.topics.length;

  List<Article> get articles => SampleDigest.articles;

  List<Article> get digest {
    if (_selectedTopics.isEmpty) {
      return const <Article>[];
    }
    return SampleDigest.articles
        .where((article) => _selectedTopics.contains(article.topic))
        .toList();
  }

  Article? get heroArticle => digest.isEmpty ? null : digest.first;

  List<Article> get digestRest =>
      digest.length <= 1 ? const [] : digest.sublist(1);

  List<Article> get savedArticles =>
      SampleDigest.articles.where((a) => _savedIds.contains(a.id)).toList();

  bool isSaved(String id) => _savedIds.contains(id);

  bool isRead(String id) => _readIds.contains(id);

  bool isTopicSelected(String topic) => _selectedTopics.contains(topic);

  void toggleTopic(String topic) {
    if (_selectedTopics.contains(topic)) {
      _selectedTopics.remove(topic);
    } else {
      _selectedTopics.add(topic);
    }
    notifyListeners();
  }

  void selectAllTopics() {
    _selectedTopics
      ..clear()
      ..addAll(SampleDigest.topics);
    notifyListeners();
  }

  void toggleSaved(String id) {
    if (!_savedIds.remove(id)) {
      _savedIds.add(id);
    }
    notifyListeners();
  }

  void markRead(String id) {
    if (_readIds.add(id)) {
      notifyListeners();
    }
  }

  void setThemeMode(ThemeMode mode) {
    if (_themeMode == mode) {
      return;
    }
    _themeMode = mode;
    notifyListeners();
  }

  void setReaderScale(double scale) {
    final clamped =
        scale.clamp(AppTheme.readerMinScale, AppTheme.readerMaxScale);
    if ((_readerScale - clamped).abs() < 0.001) {
      return;
    }
    _readerScale = clamped;
    notifyListeners();
  }

  Future<void> refresh() async {
    if (_refreshing) {
      return;
    }
    _refreshing = true;
    _error = null;
    notifyListeners();
    try {
      await Future<void>.delayed(const Duration(milliseconds: 850));
      _loading = false;
    } catch (_) {
      _error = 'تعذر تحديث موجزك الآن.';
    } finally {
      _refreshing = false;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}
