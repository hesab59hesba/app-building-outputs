import '../services/news_service.dart';

/// Lightweight hand-rolled localization for the Arabic/English editions.
class AppStrings {
  const AppStrings(this.arabic);

  final bool arabic;

  String get appTitle => arabic ? 'نيوزي' : 'Newsy';

  String get tagline =>
      arabic ? 'أخبار موثوقة من حول العالم' : 'Trusted news from around the world';

  String get searchHint => arabic ? 'ابحث عن خبر…' : 'Search the news…';

  String get clearSearch => arabic ? 'مسح البحث' : 'Clear search';

  String get refresh => arabic ? 'تحديث' : 'Refresh';

  String get retry => arabic ? 'إعادة المحاولة' : 'Retry';

  String get language => arabic ? 'English' : 'العربية';

  String get languageTooltip => arabic ? 'التبديل إلى الإنجليزية' : 'Switch to Arabic';

  String get themeTooltip => arabic ? 'تبديل المظهر' : 'Toggle theme';

  String get themeSystem => arabic ? 'حسب النظام' : 'System';

  String get themeLight => arabic ? 'فاتح' : 'Light';

  String get themeDark => arabic ? 'داكن' : 'Dark';

  String get loadingNews =>
      arabic ? 'جارٍ تحميل آخر الأخبار…' : 'Loading the latest headlines…';

  String get emptyTitle => arabic ? 'لا توجد أخبار لعرضها' : 'No stories found';

  String get emptyHint =>
      arabic ? 'جرّب تصنيفًا آخر أو كلمة بحث مختلفة.' : 'Try another category or a different search.';

  String get errorTitle => arabic ? 'تعذّر تحميل الأخبار' : 'Could not load the news';

  String get errorBody => arabic
      ? 'تحقق من اتصالك بالإنترنت ثم أعد المحاولة.'
      : 'Check your connection, then try again.';

  String get errorBlocked => arabic
      ? 'الخدمة مشغولة في هذه اللحظة، حاول مرة أخرى بعد قليل.'
      : 'The news service is busy right now — try again shortly.';

  String get visitSource => arabic ? 'مصدر الخبر' : 'From the source';

  String get visitHint => arabic
      ? 'انسخ الرابط وافتحه في المتصفح لقراءة القصة كاملة.'
      : 'Copy the link and open it in your browser to read the full story.';

  String get source => arabic ? 'المصدر' : 'Source';

  String get country => arabic ? 'الدولة' : 'Country';

  String get published => arabic ? 'النشر' : 'Published';

  String timeAgo(DateTime utcTime) {
    final Duration diff = DateTime.now().toUtc().difference(utcTime);
    if (diff.inMinutes < 1) return arabic ? 'الآن' : 'Just now';
    if (diff.inMinutes < 60) {
      return arabic ? 'قبل ${diff.inMinutes} د' : '${diff.inMinutes}m ago';
    }
    if (diff.inHours < 24) {
      return arabic ? 'قبل ${diff.inHours} س' : '${diff.inHours}h ago';
    }
    return arabic ? 'قبل ${diff.inDays} يوم' : '${diff.inDays}d ago';
  }

  String category(NewsCategory c) => switch (c) {
        NewsCategory.top => arabic ? 'الرئيسية' : 'Top',
        NewsCategory.world => arabic ? 'العالم' : 'World',
        NewsCategory.business => arabic ? 'الأعمال' : 'Business',
        NewsCategory.technology => arabic ? 'التقنية' : 'Tech',
        NewsCategory.sports => arabic ? 'الرياضة' : 'Sports',
        NewsCategory.science => arabic ? 'العلوم' : 'Science',
        NewsCategory.health => arabic ? 'الصحة' : 'Health',
      };
}
