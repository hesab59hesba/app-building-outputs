import '../models/novel.dart';

const String defaultAdminPassword = 'riwaq-admin';
const int minAdminPasswordLength = 8;

abstract class SettingKeys {
  static const locale = 'locale';
  static const themeMode = 'theme_mode';
  static const adminSalt = 'admin_salt';
  static const adminHash = 'admin_hash';
}

abstract class LibraryRepository {
  Future<void> init();

  Future<List<Novel>> fetchNovels();

  Future<Novel> createNovel({
    required NovelDraft draft,
    required String pdfSourcePath,
    String? coverSourcePath,
  });

  Future<Novel> updateNovel({
    required Novel novel,
    required NovelDraft draft,
    String? pdfSourcePath,
    String? coverSourcePath,
    bool removeCover = false,
  });

  Future<void> setPublished(int id, bool published);

  Future<void> deleteNovel(Novel novel);

  Future<void> incrementRead(int id);

  Future<void> incrementDownload(int id);

  Future<String> exportPdf(Novel novel);

  Future<bool> verifyAdminPassword(String password);

  Future<void> changeAdminPassword(String newPassword);

  Future<String?> getSetting(String key);

  Future<void> setSetting(String key, String value);

  String resolvePdfPath(Novel novel);

  String? resolveCoverPath(Novel novel);

  Future<void> dispose();
}
