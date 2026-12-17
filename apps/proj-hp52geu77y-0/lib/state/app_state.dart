import 'package:flutter/material.dart';

import '../data/seed_snippets.dart';
import '../models/snippet.dart';

class AppState extends ChangeNotifier {
  AppState({List<Snippet>? snippets})
      : _snippets = List<Snippet>.from(snippets ?? buildSeedSnippets()) {
    _savedIds.addAll(const ['s2', 's4']);
  }

  final List<Snippet> _snippets;
  final Set<String> _savedIds = <String>{};
  final Set<String> _copiedIds = <String>{};

  String _query = '';
  CodeLanguage? _language;
  ThemeMode _themeMode = ThemeMode.system;
  bool _reduceMotion = false;
  bool _isRefreshing = false;
  bool _disposed = false;
  DateTime? _lastRefresh;
  int _copyCount = 0;

  List<Snippet> get snippets => List<Snippet>.unmodifiable(_snippets);

  String get query => _query;

  CodeLanguage? get language => _language;

  ThemeMode get themeMode => _themeMode;

  bool get reduceMotion => _reduceMotion;

  bool get isRefreshing => _isRefreshing;

  DateTime? get lastRefresh => _lastRefresh;

  int get copyCount => _copyCount;

  int get savedCount => _savedIds.length;

  List<Snippet> get savedSnippets =>
      _snippets.where((snippet) => _savedIds.contains(snippet.id)).toList();

  List<Snippet> get mySnippets =>
      _snippets.where((snippet) => snippet.mine).toList();

  Snippet? get featured {
    if (_query.trim().isNotEmpty || _language != null) {
      return null;
    }
    for (final snippet in _snippets) {
      if (!snippet.mine) {
        return snippet;
      }
    }
    return null;
  }

  List<Snippet> get visibleSnippets {
    final normalized = _query.trim().toLowerCase();
    return _snippets.where((snippet) {
      final matchesLanguage =
          _language == null || snippet.language == _language;
      if (!matchesLanguage) {
        return false;
      }
      if (normalized.isEmpty) {
        return true;
      }
      final haystack = [
        snippet.title,
        snippet.summary,
        snippet.author,
        snippet.handle,
        snippet.language.label,
        snippet.code,
        ...snippet.tags,
      ].join(' ').toLowerCase();
      return haystack.contains(normalized);
    }).toList();
  }

  List<Snippet> get feedSnippets {
    final featuredSnippet = featured;
    final items = visibleSnippets;
    if (featuredSnippet == null) {
      return items;
    }
    return items.where((snippet) => snippet.id != featuredSnippet.id).toList();
  }

  bool isSaved(String id) => _savedIds.contains(id);

  bool wasCopied(String id) => _copiedIds.contains(id);

  void setQuery(String value) {
    if (_query == value) {
      return;
    }
    _query = value;
    _notify();
  }

  void setLanguage(CodeLanguage? value) {
    if (_language == value) {
      return;
    }
    _language = value;
    _notify();
  }

  void clearFilters() {
    _query = '';
    _language = null;
    _notify();
  }

  void toggleSaved(String id) {
    if (!_savedIds.remove(id)) {
      _savedIds.add(id);
    }
    _notify();
  }

  void recordCopy(String id) {
    _copiedIds.add(id);
    _copyCount += 1;
    _notify();
  }

  Snippet addSnippet({
    required String title,
    required String summary,
    required String code,
    required CodeLanguage language,
  }) {
    final snippet = Snippet(
      id: 'mine-${DateTime.now().microsecondsSinceEpoch}',
      title: title.trim(),
      summary: summary.trim(),
      code: code.trim(),
      language: language,
      author: 'أنت',
      handle: '@you',
      timeLabel: 'الآن',
      saves: 0,
      tags: [language.label, 'جديد'],
      mine: true,
    );
    _snippets.insert(0, snippet);
    _query = '';
    _language = null;
    _notify();
    return snippet;
  }

  void removeSnippet(String id) {
    _snippets.removeWhere((snippet) => snippet.id == id);
    _savedIds.remove(id);
    _copiedIds.remove(id);
    _notify();
  }

  void setThemeMode(ThemeMode mode) {
    if (_themeMode == mode) {
      return;
    }
    _themeMode = mode;
    _notify();
  }

  void setReduceMotion(bool value) {
    if (_reduceMotion == value) {
      return;
    }
    _reduceMotion = value;
    _notify();
  }

  Future<void> refresh() async {
    if (_isRefreshing) {
      return;
    }
    _isRefreshing = true;
    _notify();
    await Future<void>.delayed(const Duration(milliseconds: 650));
    _isRefreshing = false;
    _lastRefresh = DateTime.now();
    _notify();
  }

  void _notify() {
    if (!_disposed) {
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
