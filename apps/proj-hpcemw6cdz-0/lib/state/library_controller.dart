import 'dart:async';

import 'package:flutter/material.dart';

import '../core/app_strings.dart';
import '../core/book_category.dart';
import '../data/library_repository.dart';
import '../models/novel.dart';

enum NovelSort { latest, mostRead, mostDownloaded }

class LibraryController extends ChangeNotifier {
  LibraryController(this._repository);

  final LibraryRepository _repository;

  bool _initializing = true;
  bool _hasInitError = false;
  bool _disposed = false;
  List<Novel> _novels = const [];
  Locale _locale = const Locale('ar');
  ThemeMode _themeMode = ThemeMode.dark;
  bool _adminUnlocked = false;

  bool get isInitializing => _initializing;
  bool get hasInitError => _hasInitError;
  Locale get locale => _locale;
  ThemeMode get themeMode => _themeMode;
  bool get adminUnlocked => _adminUnlocked;
  List<Novel> get allNovels => _novels;
  List<Novel> get publishedNovels =>
      _novels.where((novel) => novel.published).toList(growable: false);

  int get publishedCount => _novels.where((novel) => novel.published).length;
  int get draftCount => _novels.where((novel) => !novel.published).length;
  int get totalReads => _novels.fold(0, (sum, novel) => sum + novel.readCount);
  int get totalDownloads =>
      _novels.fold(0, (sum, novel) => sum + novel.downloadCount);

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  Future<void> initialize() async {
    _initializing = true;
    _hasInitError = false;
    _notify();
    try {
      await _repository.init();
      final savedLocale = await _repository.getSetting(SettingKeys.locale);
      final savedTheme = await _repository.getSetting(SettingKeys.themeMode);
      _locale = savedLocale == 'en' ? const Locale('en') : const Locale('ar');
      _themeMode = savedTheme == 'light' ? ThemeMode.light : ThemeMode.dark;
      _novels = await _repository.fetchNovels();
    } catch (_) {
      _hasInitError = true;
    } finally {
      _initializing = false;
      _notify();
    }
  }

  Future<void> refreshNovels() async {
    try {
      _novels = await _repository.fetchNovels();
      _notify();
    } catch (_) {
      // Keep showing the last known library state if a refresh fails.
    }
  }

  Future<void> _reloadNovels() async {
    _novels = await _repository.fetchNovels();
    _notify();
  }

  Future<void> toggleLocale() async {
    final next =
        _locale.languageCode == 'ar' ? const Locale('en') : const Locale('ar');
    _locale = next;
    _notify();
    try {
      await _repository.setSetting(SettingKeys.locale, next.languageCode);
    } catch (_) {
      // The interface still switches for this session.
    }
  }

  Future<void> toggleTheme() async {
    final next =
        _themeMode == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
    _themeMode = next;
    _notify();
    try {
      await _repository.setSetting(
        SettingKeys.themeMode,
        next == ThemeMode.light ? 'light' : 'dark',
      );
    } catch (_) {
      // The interface still switches for this session.
    }
  }

  Future<bool> unlockAdmin(String password) async {
    final unlocked = await _repository.verifyAdminPassword(password);
    if (unlocked) {
      _adminUnlocked = true;
      _notify();
    }
    return unlocked;
  }

  void lockAdmin() {
    _adminUnlocked = false;
    _notify();
  }

  Future<bool> changeAdminPassword(
    String currentPassword,
    String newPassword,
  ) async {
    final verified = await _repository.verifyAdminPassword(currentPassword);
    if (!verified) return false;
    await _repository.changeAdminPassword(newPassword);
    return true;
  }

  Future<void> createNovel(
    NovelDraft draft, {
    required String pdfSourcePath,
    String? coverSourcePath,
  }) async {
    await _repository.createNovel(
      draft: draft,
      pdfSourcePath: pdfSourcePath,
      coverSourcePath: coverSourcePath,
    );
    await _reloadNovels();
  }

  Future<void> updateNovel(
    Novel novel,
    NovelDraft draft, {
    String? pdfSourcePath,
    String? coverSourcePath,
    bool removeCover = false,
  }) async {
    await _repository.updateNovel(
      novel: novel,
      draft: draft,
      pdfSourcePath: pdfSourcePath,
      coverSourcePath: coverSourcePath,
      removeCover: removeCover,
    );
    await _reloadNovels();
  }

  Future<void> setPublished(Novel novel, bool published) async {
    await _repository.setPublished(novel.id, published);
    await _reloadNovels();
  }

  Future<void> deleteNovel(Novel novel) async {
    await _repository.deleteNovel(novel);
    await _reloadNovels();
  }

  Future<void> recordRead(Novel novel) async {
    await _repository.incrementRead(novel.id);
    await _reloadNovels();
  }

  Future<String> downloadNovel(Novel novel) async {
    final location = await _repository.exportPdf(novel);
    try {
      await _repository.incrementDownload(novel.id);
      await _reloadNovels();
    } catch (_) {
      // The export already succeeded; a failed counter update must not hide it.
    }
    return location;
  }

  String pdfPathFor(Novel novel) => _repository.resolvePdfPath(novel);
  String? coverPathFor(Novel novel) => _repository.resolveCoverPath(novel);

  Map<BookCategory, int> categoryCounts() {
    final counts = <BookCategory, int>{};
    for (final novel in _novels) {
      if (!novel.published) continue;
      counts.update(novel.category, (value) => value + 1, ifAbsent: () => 1);
    }
    return counts;
  }

  Novel? novelById(int id) {
    for (final novel in _novels) {
      if (novel.id == id) return novel;
    }
    return null;
  }

  List<Novel> latestPublished({int limit = 8}) {
    return queryPublished(sort: NovelSort.latest).take(limit).toList();
  }

  List<Novel> mostDownloaded({int limit = 5}) {
    return queryPublished(sort: NovelSort.mostDownloaded).take(limit).toList();
  }

  List<Novel> mostRead({int limit = 8}) {
    return queryPublished(sort: NovelSort.mostRead).take(limit).toList();
  }

  List<Novel> similarTo(Novel novel, {int limit = 6}) {
    return queryPublished(
      categoryKey: novel.category.key,
      sort: NovelSort.mostRead,
    ).where((item) => item.id != novel.id).take(limit).toList();
  }

  List<Novel> queryPublished({
    String? categoryKey,
    String query = '',
    NovelSort sort = NovelSort.latest,
  }) {
    final normalizedQuery = _normalize(query);
    final arabic = const AppStrings('ar');
    final english = const AppStrings('en');
    final result = _novels.where((novel) {
      if (!novel.published) return false;
      if (categoryKey != null && novel.category.key != categoryKey) {
        return false;
      }
      if (normalizedQuery.isEmpty) return true;
      final haystack = _normalize(
        '${novel.title} ${novel.author} ${novel.description} '
        '${novel.category.key} '
        '${arabic.categoryLabel(novel.category)} '
        '${english.categoryLabel(novel.category)}',
      );
      return haystack.contains(normalizedQuery);
    }).toList();

    int byNewest(Novel a, Novel b) {
      final created = b.createdAt.compareTo(a.createdAt);
      return created != 0 ? created : b.id.compareTo(a.id);
    }

    switch (sort) {
      case NovelSort.latest:
        result.sort(byNewest);
        break;
      case NovelSort.mostRead:
        result.sort((a, b) {
          final reads = b.readCount.compareTo(a.readCount);
          return reads != 0 ? reads : byNewest(a, b);
        });
        break;
      case NovelSort.mostDownloaded:
        result.sort((a, b) {
          final downloads = b.downloadCount.compareTo(a.downloadCount);
          return downloads != 0 ? downloads : byNewest(a, b);
        });
        break;
    }
    return result;
  }

  String _normalize(String input) {
    var value = input.toLowerCase().trim();
    value = value.replaceAll(
      RegExp(r'[\u064B-\u065F\u0670\u0640\u06D6-\u06ED]'),
      '',
    );
    value = value
        .replaceAll(RegExp('[أإآٱ]'), 'ا')
        .replaceAll('ى', 'ي')
        .replaceAll('ة', 'ه')
        .replaceAll('ؤ', 'و')
        .replaceAll('ئ', 'ي');
    value = value.replaceAll(RegExp(r'\s+'), ' ');
    return value;
  }

  @override
  void dispose() {
    _disposed = true;
    unawaited(_repository.dispose());
    super.dispose();
  }
}
