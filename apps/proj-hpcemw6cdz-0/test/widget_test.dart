import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:riwaq/app.dart';
import 'package:riwaq/data/library_repository.dart';
import 'package:riwaq/models/novel.dart';

class _FakeLibraryRepository implements LibraryRepository {
  final List<Novel> _novels = [];
  final Map<String, String> _settings = {};
  String _adminPassword = defaultAdminPassword;
  int _nextId = 1;

  @override
  Future<void> init() async {}

  @override
  Future<List<Novel>> fetchNovels() async => List.unmodifiable(_novels);

  @override
  Future<Novel> createNovel({
    required NovelDraft draft,
    required String pdfSourcePath,
    String? coverSourcePath,
  }) async {
    final now = DateTime.now();
    final novel = Novel(
      id: _nextId++,
      title: draft.title,
      author: draft.author,
      description: draft.description,
      category: draft.category,
      pages: draft.pages,
      pdfPath: 'pdfs/book_${_nextId - 1}.pdf',
      coverPath:
          coverSourcePath == null ? null : 'covers/cover_${_nextId - 1}.jpg',
      published: draft.published,
      createdAt: now,
      updatedAt: now,
      readCount: 0,
      downloadCount: 0,
    );
    _novels.add(novel);
    return novel;
  }

  @override
  Future<Novel> updateNovel({
    required Novel novel,
    required NovelDraft draft,
    String? pdfSourcePath,
    String? coverSourcePath,
    bool removeCover = false,
  }) async {
    final index = _novels.indexWhere((item) => item.id == novel.id);
    if (index < 0) throw StateError('not found');
    final updated = Novel(
      id: novel.id,
      title: draft.title,
      author: draft.author,
      description: draft.description,
      category: draft.category,
      pages: draft.pages,
      pdfPath: pdfSourcePath ?? novel.pdfPath,
      coverPath: coverSourcePath ?? (removeCover ? null : novel.coverPath),
      published: draft.published,
      createdAt: novel.createdAt,
      updatedAt: DateTime.now(),
      readCount: novel.readCount,
      downloadCount: novel.downloadCount,
    );
    _novels[index] = updated;
    return updated;
  }

  @override
  Future<void> setPublished(int id, bool published) async {
    final index = _novels.indexWhere((item) => item.id == id);
    if (index < 0) throw StateError('not found');
    final novel = _novels[index];
    _novels[index] = Novel(
      id: novel.id,
      title: novel.title,
      author: novel.author,
      description: novel.description,
      category: novel.category,
      pages: novel.pages,
      pdfPath: novel.pdfPath,
      coverPath: novel.coverPath,
      published: published,
      createdAt: novel.createdAt,
      updatedAt: DateTime.now(),
      readCount: novel.readCount,
      downloadCount: novel.downloadCount,
    );
  }

  @override
  Future<void> deleteNovel(Novel novel) async {
    _novels.removeWhere((item) => item.id == novel.id);
  }

  @override
  Future<void> incrementRead(int id) async {}

  @override
  Future<void> incrementDownload(int id) async {}

  @override
  Future<String> exportPdf(Novel novel) async => '/tmp/${novel.pdfPath}';

  @override
  Future<bool> verifyAdminPassword(String password) async =>
      password == _adminPassword;

  @override
  Future<void> changeAdminPassword(String newPassword) async {
    _adminPassword = newPassword;
  }

  @override
  Future<String?> getSetting(String key) async => _settings[key];

  @override
  Future<void> setSetting(String key, String value) async {
    _settings[key] = value;
  }

  @override
  String resolvePdfPath(Novel novel) => '/tmp/${novel.pdfPath}';

  @override
  String? resolveCoverPath(Novel novel) =>
      novel.coverPath == null ? null : '/tmp/${novel.coverPath}';

  @override
  Future<void> dispose() async {}
}

void main() {
  testWidgets('shows the empty library and switches language', (tester) async {
    await tester.pumpWidget(RiwaqApp(repository: _FakeLibraryRepository()));
    await tester.pumpAndSettle();

    expect(find.text('رِواق'), findsWidgets);
    expect(find.text('المكتبة بانتظار أول حكاية'), findsOneWidget);

    await tester.tap(find.text('EN'));
    await tester.pumpAndSettle();

    expect(find.text('The library awaits its first story'), findsOneWidget);
    expect(find.text('Discover'), findsOneWidget);
  });

  testWidgets(
      'admin panel rejects a wrong password and unlocks with the default one', (
    tester,
  ) async {
    await tester.pumpWidget(RiwaqApp(repository: _FakeLibraryRepository()));
    await tester.pumpAndSettle();

    await tester.tap(find.text('الإدارة'));
    await tester.pumpAndSettle();
    expect(find.text('دخول المشرف'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'not-the-password');
    await tester.tap(find.text('فتح لوحة الإدارة'));
    await tester.pumpAndSettle();
    expect(
      find.text('كلمة المرور غير صحيحة. حاول مرة أخرى.'),
      findsOneWidget,
    );

    await tester.enterText(find.byType(TextField), defaultAdminPassword);
    await tester.tap(find.text('فتح لوحة الإدارة'));
    await tester.pumpAndSettle();
    expect(find.text('روايات المكتبة'), findsOneWidget);
    expect(find.text('إضافة رواية جديدة'), findsWidgets);
  });
}
