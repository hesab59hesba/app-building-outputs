import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:file_saver/file_saver.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart'
    show databaseFactoryFfi, sqfliteFfiInit;

import '../models/library_exception.dart';
import '../models/novel.dart';
import 'file_validation.dart';
import 'library_repository.dart';

class LocalLibraryRepository implements LibraryRepository {
  static const _databaseName = 'riwaq.db';
  static const _databaseVersion = 1;

  Database? _database;
  Directory? _root;
  bool _initialized = false;
  final Random _random = Random.secure();

  Database get _db {
    final db = _database;
    if (db == null) {
      throw const LibraryException(LibraryErrorCode.notInitialized);
    }
    return db;
  }

  Directory get _rootDirectory {
    final root = _root;
    if (root == null) {
      throw const LibraryException(LibraryErrorCode.notInitialized);
    }
    return root;
  }

  @override
  Future<void> init() async {
    if (_initialized) return;
    if (Platform.isLinux || Platform.isWindows) {
      sqfliteFfiInit();
      databaseFactory = databaseFactoryFfi;
    }
    final base = await getApplicationDocumentsDirectory();
    final root = Directory(p.join(base.path, 'riwaq_library'));
    await root.create(recursive: true);
    await Directory(p.join(root.path, 'pdfs')).create(recursive: true);
    await Directory(p.join(root.path, 'covers')).create(recursive: true);
    final db = await openDatabase(
      p.join(root.path, _databaseName),
      version: _databaseVersion,
      onCreate: _onCreate,
    );
    _root = root;
    _database = db;
    try {
      await _seedAdmin();
      _initialized = true;
    } catch (_) {
      await db.close();
      _database = null;
      _root = null;
      rethrow;
    }
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE novels (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT NOT NULL,
        author TEXT NOT NULL,
        description TEXT NOT NULL,
        category TEXT NOT NULL,
        pages INTEGER,
        pdf_path TEXT NOT NULL,
        cover_path TEXT,
        published INTEGER NOT NULL DEFAULT 0,
        created_at INTEGER NOT NULL,
        updated_at INTEGER NOT NULL,
        read_count INTEGER NOT NULL DEFAULT 0,
        download_count INTEGER NOT NULL DEFAULT 0
      )
    ''');
    await db.execute(
      'CREATE INDEX idx_novels_published ON novels (published, created_at DESC)',
    );
    await db.execute('''
      CREATE TABLE settings (
        key TEXT PRIMARY KEY,
        value TEXT NOT NULL
      )
    ''');
  }

  Future<void> _seedAdmin() async {
    final salt = await getSetting(SettingKeys.adminSalt);
    final hash = await getSetting(SettingKeys.adminHash);
    if (salt == null || salt.isEmpty || hash == null || hash.isEmpty) {
      final newSalt = _randomHex(16);
      await setSetting(SettingKeys.adminSalt, newSalt);
      await setSetting(
        SettingKeys.adminHash,
        _hashPassword(defaultAdminPassword, newSalt),
      );
    }
  }

  @override
  Future<List<Novel>> fetchNovels() async {
    final rows = await _db.query('novels', orderBy: 'created_at DESC, id DESC');
    return rows.map(Novel.fromMap).toList(growable: false);
  }

  Future<Novel?> _fetchById(int id) async {
    final rows = await _db.query(
      'novels',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return Novel.fromMap(rows.first);
  }

  NovelDraft _cleanDraft(NovelDraft draft) {
    final title = draft.title.trim();
    final author = draft.author.trim();
    final description = draft.description.trim();
    final pages = draft.pages;
    if (title.length < 2 ||
        title.length > 120 ||
        author.length < 2 ||
        author.length > 80 ||
        description.length < 10 ||
        description.length > 2000 ||
        (pages != null && (pages < 1 || pages > 10000))) {
      throw const LibraryException(LibraryErrorCode.invalidDraft);
    }
    return NovelDraft(
      title: title,
      author: author,
      description: description,
      category: draft.category,
      pages: pages,
      published: draft.published,
    );
  }

  Map<String, Object?> _draftMap(NovelDraft draft) => {
        'title': draft.title,
        'author': draft.author,
        'description': draft.description,
        'category': draft.category.key,
        'pages': draft.pages,
        'published': draft.published ? 1 : 0,
      };

  @override
  Future<Novel> createNovel({
    required NovelDraft draft,
    required String pdfSourcePath,
    String? coverSourcePath,
  }) async {
    final clean = _cleanDraft(draft);
    await validatePdfSource(pdfSourcePath);
    String? coverExtension;
    if (coverSourcePath != null) {
      coverExtension = await validateCoverSource(coverSourcePath);
    }
    final stamp = _uniqueStamp();
    final pdfRelative = p.posix.join('pdfs', 'book_$stamp.pdf');
    final pdfDestination = File(p.join(_rootDirectory.path, pdfRelative));
    File? coverDestination;
    String? coverRelative;
    try {
      await _copyIntoLibrary(File(pdfSourcePath), pdfDestination);
      if (coverSourcePath != null) {
        coverRelative = p.posix.join('covers', 'cover_$stamp.$coverExtension');
        coverDestination = File(p.join(_rootDirectory.path, coverRelative));
        await _copyIntoLibrary(File(coverSourcePath), coverDestination);
      }
      final now = DateTime.now().millisecondsSinceEpoch;
      final id = await _db.insert('novels', {
        ..._draftMap(clean),
        'pdf_path': pdfRelative,
        'cover_path': coverRelative,
        'created_at': now,
        'updated_at': now,
        'read_count': 0,
        'download_count': 0,
      });
      final created = await _fetchById(id);
      if (created == null) {
        throw const LibraryException(LibraryErrorCode.saveFailed);
      }
      return created;
    } catch (error) {
      await _deleteAbsolute(pdfDestination);
      if (coverDestination != null) await _deleteAbsolute(coverDestination);
      if (error is LibraryException) rethrow;
      throw LibraryException(LibraryErrorCode.saveFailed, error);
    }
  }

  @override
  Future<Novel> updateNovel({
    required Novel novel,
    required NovelDraft draft,
    String? pdfSourcePath,
    String? coverSourcePath,
    bool removeCover = false,
  }) async {
    final existing = await _fetchById(novel.id);
    if (existing == null) {
      throw const LibraryException(LibraryErrorCode.notFound);
    }
    final clean = _cleanDraft(draft);
    String? newPdfRelative;
    File? newPdfFile;
    String? newCoverRelative;
    File? newCoverFile;
    String? coverExtension;

    Future<void> cleanupNewFiles() async {
      if (newPdfFile != null) await _deleteAbsolute(newPdfFile);
      if (newCoverFile != null) await _deleteAbsolute(newCoverFile);
    }

    try {
      if (pdfSourcePath != null) {
        await validatePdfSource(pdfSourcePath);
        final stamp = _uniqueStamp();
        newPdfRelative = p.posix.join('pdfs', 'book_$stamp.pdf');
        newPdfFile = File(p.join(_rootDirectory.path, newPdfRelative));
        await _copyIntoLibrary(File(pdfSourcePath), newPdfFile);
      }
      if (coverSourcePath != null) {
        coverExtension = await validateCoverSource(coverSourcePath);
        final stamp = _uniqueStamp();
        newCoverRelative =
            p.posix.join('covers', 'cover_$stamp.$coverExtension');
        newCoverFile = File(p.join(_rootDirectory.path, newCoverRelative));
        await _copyIntoLibrary(File(coverSourcePath), newCoverFile);
      }
    } catch (error) {
      await cleanupNewFiles();
      if (error is LibraryException) rethrow;
      throw LibraryException(LibraryErrorCode.saveFailed, error);
    }

    final nextPdfRelative = newPdfRelative ?? existing.pdfPath;
    final nextCoverRelative =
        newCoverRelative ?? (removeCover ? null : existing.coverPath);

    try {
      final rows = await _db.update(
        'novels',
        {
          ..._draftMap(clean),
          'pdf_path': nextPdfRelative,
          'cover_path': nextCoverRelative,
          'updated_at': DateTime.now().millisecondsSinceEpoch,
        },
        where: 'id = ?',
        whereArgs: [novel.id],
      );
      if (rows == 0) {
        throw const LibraryException(LibraryErrorCode.notFound);
      }
    } catch (error) {
      await cleanupNewFiles();
      if (error is LibraryException) rethrow;
      throw LibraryException(LibraryErrorCode.saveFailed, error);
    }

    if (newPdfRelative != null && existing.pdfPath != nextPdfRelative) {
      await _deleteRelative(existing.pdfPath);
    }
    if (existing.coverPath != null && existing.coverPath != nextCoverRelative) {
      await _deleteRelative(existing.coverPath!);
    }

    final updated = await _fetchById(novel.id);
    if (updated == null) {
      throw const LibraryException(LibraryErrorCode.notFound);
    }
    return updated;
  }

  @override
  Future<void> setPublished(int id, bool published) async {
    final rows = await _db.update(
      'novels',
      {
        'published': published ? 1 : 0,
        'updated_at': DateTime.now().millisecondsSinceEpoch,
      },
      where: 'id = ?',
      whereArgs: [id],
    );
    if (rows == 0) {
      throw const LibraryException(LibraryErrorCode.notFound);
    }
  }

  @override
  Future<void> deleteNovel(Novel novel) async {
    await _db.delete('novels', where: 'id = ?', whereArgs: [novel.id]);
    await _deleteRelative(novel.pdfPath);
    if (novel.coverPath != null) {
      await _deleteRelative(novel.coverPath!);
    }
  }

  @override
  Future<void> incrementRead(int id) async {
    final rows = await _db.rawUpdate(
      'UPDATE novels SET read_count = read_count + 1 WHERE id = ?',
      [id],
    );
    if (rows == 0) {
      throw const LibraryException(LibraryErrorCode.notFound);
    }
  }

  @override
  Future<void> incrementDownload(int id) async {
    final rows = await _db.rawUpdate(
      'UPDATE novels SET download_count = download_count + 1 WHERE id = ?',
      [id],
    );
    if (rows == 0) {
      throw const LibraryException(LibraryErrorCode.notFound);
    }
  }

  @override
  Future<String> exportPdf(Novel novel) async {
    final source = File(resolvePdfPath(novel));
    if (!await source.exists()) {
      throw const LibraryException(LibraryErrorCode.sourceMissing);
    }
    final name = _downloadName(novel.title);
    try {
      final location = await FileSaver.instance.saveToDownloads(
        name: name,
        filePath: source.path,
        fileExtension: 'pdf',
        mimeType: MimeType.pdf,
        subfolder: 'RIWAQ',
      );
      if (location != null && location.isNotEmpty) return location;
    } catch (_) {
      // iOS has no shared Downloads folder, and older Android versions can
      // refuse public writes; fall through to the app documents export.
    }
    try {
      final location = await FileSaver.instance.saveFile(
        name: name,
        filePath: source.path,
        fileExtension: 'pdf',
        mimeType: MimeType.pdf,
      );
      if (location.isNotEmpty) return location;
    } catch (error) {
      throw LibraryException(LibraryErrorCode.exportFailed, error);
    }
    throw const LibraryException(LibraryErrorCode.exportFailed);
  }

  String _downloadName(String title) {
    final cleaned = title
        .trim()
        .replaceAll(RegExp(r'[\\/:*?"<>|\x00-\x1F]'), ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
    if (cleaned.isEmpty) return 'RIWAQ-book';
    return cleaned.length > 80 ? cleaned.substring(0, 80).trim() : cleaned;
  }

  @override
  Future<bool> verifyAdminPassword(String password) async {
    final salt = await getSetting(SettingKeys.adminSalt);
    final expected = await getSetting(SettingKeys.adminHash);
    if (salt == null || expected == null) return false;
    final actual = _hashPassword(password, salt);
    return _constantTimeEquals(actual, expected);
  }

  @override
  Future<void> changeAdminPassword(String newPassword) async {
    if (newPassword.trim().length < minAdminPasswordLength) {
      throw const LibraryException(LibraryErrorCode.passwordTooShort);
    }
    final salt = _randomHex(16);
    final hash = _hashPassword(newPassword, salt);
    await _db.transaction((txn) async {
      await txn.insert(
        'settings',
        {'key': SettingKeys.adminSalt, 'value': salt},
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
      await txn.insert(
        'settings',
        {'key': SettingKeys.adminHash, 'value': hash},
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    });
  }

  @override
  Future<String?> getSetting(String key) async {
    final rows = await _db.query(
      'settings',
      columns: ['value'],
      where: 'key = ?',
      whereArgs: [key],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return rows.first['value'] as String?;
  }

  @override
  Future<void> setSetting(String key, String value) async {
    await _db.insert(
      'settings',
      {'key': key, 'value': value},
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  @override
  String resolvePdfPath(Novel novel) {
    final root = _root?.path;
    if (root == null || p.isAbsolute(novel.pdfPath)) return novel.pdfPath;
    return p.join(root, novel.pdfPath);
  }

  @override
  String? resolveCoverPath(Novel novel) {
    final cover = novel.coverPath;
    if (cover == null) return null;
    final root = _root?.path;
    if (root == null || p.isAbsolute(cover)) return cover;
    return p.join(root, cover);
  }

  String _hashPassword(String password, String salt) {
    return sha256.convert(utf8.encode('$salt::$password')).toString();
  }

  bool _constantTimeEquals(String a, String b) {
    if (a.length != b.length) return false;
    var difference = 0;
    for (var i = 0; i < a.length; i++) {
      difference |= a.codeUnitAt(i) ^ b.codeUnitAt(i);
    }
    return difference == 0;
  }

  String _randomHex(int bytes) {
    final buffer = StringBuffer();
    for (var i = 0; i < bytes; i++) {
      buffer.write(_random.nextInt(256).toRadixString(16).padLeft(2, '0'));
    }
    return buffer.toString();
  }

  String _uniqueStamp() {
    final micros = DateTime.now().microsecondsSinceEpoch;
    final suffix = _random.nextInt(0xFFFFFF).toRadixString(16).padLeft(6, '0');
    return '${micros}_$suffix';
  }

  Future<void> _copyIntoLibrary(File source, File destination) async {
    try {
      await destination.parent.create(recursive: true);
      await source.copy(destination.path);
    } on FileSystemException catch (error) {
      throw LibraryException(LibraryErrorCode.saveFailed, error);
    }
  }

  Future<void> _deleteAbsolute(File file) async {
    try {
      if (await file.exists()) await file.delete();
    } catch (_) {
      // Best-effort cleanup of orphaned library files.
    }
  }

  Future<void> _deleteRelative(String relativePath) async {
    final root = _root;
    if (root == null) return;
    if (p.isAbsolute(relativePath)) {
      await _deleteAbsolute(File(relativePath));
      return;
    }
    final resolved = p.normalize(p.join(root.path, relativePath));
    final normalizedRoot = p.normalize(root.path);
    if (!p.equals(resolved, normalizedRoot) &&
        !p.isWithin(normalizedRoot, resolved)) {
      return;
    }
    await _deleteAbsolute(File(resolved));
  }

  @override
  Future<void> dispose() async {
    final db = _database;
    _database = null;
    _root = null;
    _initialized = false;
    if (db != null) {
      await db.close();
    }
  }
}
