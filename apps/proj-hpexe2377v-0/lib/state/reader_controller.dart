import 'package:flutter/material.dart';

import '../data/sample_library.dart';
import '../models/reader_document.dart';
import '../models/reading_preferences.dart';

class ReaderController extends ChangeNotifier {
  ReaderController({DateTime? now}) {
    _documents = initialLibrary(now ?? DateTime.now());
    _activeDocumentId = _documents.first.id;
  }

  late List<ReaderDocument> _documents;
  String? _activeDocumentId;
  ThemeMode _themeMode = ThemeMode.system;
  int _tabIndex = 0;
  ReadingPreferences _preferences = const ReadingPreferences();

  List<ReaderDocument> get documents =>
      List<ReaderDocument>.unmodifiable(_documents);
  String? get activeDocumentId => _activeDocumentId;
  ThemeMode get themeMode => _themeMode;
  int get tabIndex => _tabIndex;
  ReadingPreferences get preferences => _preferences;

  ReaderDocument? get activeDocument {
    final id = _activeDocumentId;
    if (id == null) return null;
    for (final document in _documents) {
      if (document.id == id) return document;
    }
    return null;
  }

  int get remainingMinutesTotal => _documents
      .where((document) => !document.isCompleted)
      .fold<int>(0, (total, document) => total + document.remainingMinutes);

  bool containsDocument(String id) {
    return _documents.any((document) => document.id == id);
  }

  void setTab(int index) {
    final next = index.clamp(0, 2).toInt();
    if (next == _tabIndex) return;
    _tabIndex = next;
    if (next == 1 && activeDocument == null && _documents.isNotEmpty) {
      _activeDocumentId = _documents.first.id;
    }
    notifyListeners();
  }

  void setThemeMode(ThemeMode mode) {
    if (_themeMode == mode) return;
    _themeMode = mode;
    notifyListeners();
  }

  void toggleAppearance(Brightness currentBrightness) {
    setThemeMode(
      currentBrightness == Brightness.dark ? ThemeMode.light : ThemeMode.dark,
    );
  }

  void openDocument(String id) {
    final index = _documents.indexWhere((document) => document.id == id);
    if (index == -1) return;
    final document = _documents[index];
    _documents[index] = document.copyWith(lastOpenedAt: DateTime.now());
    _activeDocumentId = id;
    _tabIndex = 1;
    notifyListeners();
  }

  void goToPage(String documentId, int page) {
    final index =
        _documents.indexWhere((document) => document.id == documentId);
    if (index == -1) return;
    final document = _documents[index];
    if (document.pageCount == 0) return;
    final nextPage = page.clamp(0, document.pageCount - 1).toInt();
    _documents[index] = document.copyWith(
      currentPage: nextPage,
      lastOpenedAt: DateTime.now(),
    );
    notifyListeners();
  }

  void toggleBookmark(String documentId, int page) {
    final index =
        _documents.indexWhere((document) => document.id == documentId);
    if (index == -1) return;
    final document = _documents[index];
    if (page < 0 || page >= document.pageCount) return;
    final next = Set<int>.from(document.bookmarkedPages);
    if (!next.add(page)) {
      next.remove(page);
    }
    _documents[index] = document.copyWith(bookmarkedPages: next);
    notifyListeners();
  }

  void markCompleted(String documentId) {
    final index =
        _documents.indexWhere((document) => document.id == documentId);
    if (index == -1) return;
    final document = _documents[index];
    _documents[index] = document.copyWith(
      isCompleted: true,
      lastOpenedAt: DateTime.now(),
    );
    notifyListeners();
  }

  void addDocument(ReaderDocument document) {
    _documents.insert(0, document);
    if (_activeDocumentId == null) {
      _activeDocumentId = document.id;
    }
    notifyListeners();
  }

  void insertDocument(ReaderDocument document, int index) {
    final position = index.clamp(0, _documents.length).toInt();
    _documents.insert(position, document);
    _activeDocumentId ??= document.id;
    notifyListeners();
  }

  void removeDocument(String documentId) {
    final index =
        _documents.indexWhere((document) => document.id == documentId);
    if (index == -1) return;
    _documents.removeAt(index);
    if (_activeDocumentId == documentId) {
      _activeDocumentId = _documents.isEmpty ? null : _documents.first.id;
    }
    notifyListeners();
  }

  void updatePreferences(ReadingPreferences preferences) {
    _preferences = preferences;
    notifyListeners();
  }

  void resetPreferences() {
    updatePreferences(const ReadingPreferences());
  }

  void resetLibrary({DateTime? now}) {
    _documents = initialLibrary(now ?? DateTime.now());
    _activeDocumentId = _documents.first.id;
    _tabIndex = 0;
    notifyListeners();
  }
}
