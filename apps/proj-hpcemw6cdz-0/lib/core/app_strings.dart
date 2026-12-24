import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../models/library_exception.dart';
import 'book_category.dart';

class AppStrings {
  const AppStrings(this.languageCode);

  final String languageCode;

  static const LocalizationsDelegate<AppStrings> delegate =
      _AppStringsDelegate();

  static const List<Locale> supportedLocales = [Locale('ar'), Locale('en')];

  static AppStrings of(BuildContext context) {
    return Localizations.of<AppStrings>(context, AppStrings) ??
        const AppStrings('ar');
  }

  bool get isArabic => languageCode == 'ar';

  String _t(String ar, String en) => isArabic ? ar : en;

  String get appName => _t('رِواق', 'RIWAQ');
  String get appNameLatin => 'RIWAQ';
  String get tagline => _t(
      'مكتبة مفتوحة للروايات والكتب', 'An open library for novels and books');
  String get heroKicker =>
      _t('مكتبة إلكترونية مفتوحة', 'An open digital library');
  String get heroHeading =>
      _t('اقرأ ما يستحقّ البقاء.', 'Read what deserves to remain.');
  String get heroBody => _t(
        'روايات وكتب PDF مختارة بعناية. تصفّح، اقرأ داخل التطبيق، وحمّل نسختك مباشرة، بلا حسابات ولا تعقيد.',
        'Thoughtfully chosen novels and PDF books. Browse, read in the app, and download your copy directly, with no accounts and no friction.',
      );
  String get searchHint =>
      _t('ابحث عن رواية أو كاتب...', 'Search for a novel or author...');
  String get searchLabel => _t('البحث في المكتبة', 'Search the library');
  String get clearSearch => _t('مسح البحث', 'Clear search');
  String get searchResultsTitle => _t('نتائج البحث', 'Search results');
  String get noResultsTitle =>
      _t('لم نجد ما يطابق بحثك', 'Nothing matched your search');
  String get noResultsBody => _t(
        'جرّب كلمة أخرى، أو امسح البحث لاستكشاف المكتبة كاملة.',
        'Try a different word, or clear the search to explore the whole library.',
      );
  String get clearFilters => _t('مسح البحث والتصنيف', 'Clear search and genre');

  String get changeLanguageTooltip =>
      _t('Switch to English', 'التبديل إلى العربية');
  String get languageButtonLabel => _t('EN', 'عربي');
  String get switchToDarkTooltip =>
      _t('التبديل إلى الوضع الداكن', 'Switch to dark mode');
  String get switchToLightTooltip =>
      _t('التبديل إلى الوضع الفاتح', 'Switch to light mode');
  String get themeToggleLabel => _t('تبديل المظهر', 'Toggle theme');

  String get navDiscover => _t('اكتشف', 'Discover');
  String get navLibrary => _t('المكتبة', 'Library');
  String get navAdmin => _t('الإدارة', 'Admin');
  String get adminTooltip =>
      _t('لوحة الإدارة المحمية', 'Password-protected admin panel');

  String get noAccountsLabel => _t('بلا حسابات', 'No accounts');
  String get readInAppLabel => _t('قراءة داخل التطبيق', 'Read in the app');
  String get directDownloadLabel => _t('تحميل مباشر', 'Direct download');
  String get categoriesTitle => _t('تصفّح التصنيفات', 'Browse genres');
  String get allCategories => _t('الكل', 'All');
  String get latestTitle => _t('أحدث الإضافات', 'Latest additions');
  String get latestSubtitle =>
      _t('أحدث الروايات المنشورة على الرفّ', 'The newest novels on the shelf');
  String get mostDownloadedTitle => _t('الأكثر تحميلاً', 'Most downloaded');
  String get mostDownloadedSubtitle => _t('ما يختاره القرّاء ليأخذوه معهم',
      'What readers choose to take with them');
  String get mostReadTitle => _t('الأكثر قراءة', 'Most read');
  String get mostReadSubtitle => _t('الروايات التي لا يتركها القرّاء',
      'The novels readers keep returning to');
  String get seeAll => _t('عرض الكل', 'See all');
  String get homeFooter => _t(
      'كتبك تبقى على جهازك، ولا تُرسل إلى أي خدمة خارجية.',
      'Your books stay on your device and are never sent to an external service.');

  String get libraryTitle => _t('المكتبة', 'Library');
  String get sortBy => _t('ترتيب النتائج', 'Sort results');
  String get sortLatest => _t('الأحدث أولاً', 'Newest first');
  String get sortMostRead => _t('الأكثر قراءة', 'Most read');
  String get sortMostDownloaded => _t('الأكثر تحميلاً', 'Most downloaded');

  String bookCount(int count) {
    if (isArabic) {
      if (count == 0) return 'لا روايات منشورة';
      if (count == 1) return 'رواية واحدة';
      if (count == 2) return 'روايتان';
      if (count >= 3 && count <= 10) return '$count روايات';
      return '$count رواية';
    }
    if (count == 0) return 'No published novels';
    return count == 1 ? '1 novel' : '$count novels';
  }

  String resultCount(int count) {
    if (isArabic) {
      if (count == 0) return 'لا نتائج';
      if (count == 1) return 'نتيجة واحدة';
      if (count == 2) return 'نتيجتان';
      if (count >= 3 && count <= 10) return '$count نتائج';
      return '$count نتيجة';
    }
    if (count == 0) return 'No results';
    return count == 1 ? '1 result' : '$count results';
  }

  String compactNumber(int value) {
    String trim(String input) =>
        input.endsWith('.0') ? input.substring(0, input.length - 2) : input;
    if (value < 1000) return '$value';
    if (value < 1000000) {
      final number = value / 1000;
      final text = trim(number.toStringAsFixed(number >= 100 ? 0 : 1));
      return isArabic ? '$text ألف' : '${text}K';
    }
    final number = value / 1000000;
    final text = trim(number.toStringAsFixed(number >= 100 ? 0 : 1));
    return isArabic ? '$text مليون' : '${text}M';
  }

  String pageCount(int pages) =>
      _t('$pages صفحة', pages == 1 ? '1 page' : '$pages pages');
  String readsMeta(int count) =>
      _t('$count قراءة', count == 1 ? '1 read' : '$count reads');
  String downloadsMeta(int count) =>
      _t('$count تحميل', count == 1 ? '1 download' : '$count downloads');
  String get readsLabel => _t('قراءة', 'Reads');
  String get downloadsLabel => _t('تحميل', 'Downloads');
  String get pagesLabelShort => _t('صفحة', 'Pages');

  String get emptyLibraryTitle =>
      _t('المكتبة بانتظار أول حكاية', 'The library awaits its first story');
  String get emptyLibraryBody => _t(
        'لم تُضف أي رواية بعد. ابدأ من لوحة الإدارة برفع أول ملف PDF، وسيظهر هنا فوراً للقرّاء.',
        'No novels have been added yet. Upload the first PDF from the admin panel and it will appear here for readers right away.',
      );
  String get emptyLibraryAdminCta =>
      _t('للمشرف: افتح لوحة الإدارة', 'For the admin: open the panel');
  String get libraryEmptyTitle =>
      _t('لا توجد روايات منشورة بعد', 'No published novels yet');
  String get libraryEmptyBody => _t(
        'المكتبة فارغة حالياً. عُد قريباً، أو أضف أول رواية من لوحة الإدارة المحمية.',
        'The library is empty right now. Come back soon, or add the first novel from the protected admin panel.',
      );
  String get openAdminCta => _t('فتح لوحة الإدارة', 'Open admin panel');

  String get readNow => _t('اقرأ الآن', 'Read now');
  String get downloadPdf => _t('تحميل PDF', 'Download PDF');
  String get downloading => _t('جارٍ التحميل...', 'Downloading...');
  String get downloadSavedTitle =>
      _t('تم حفظ ملف الرواية', 'Your copy is ready');
  String get downloadSavedBody => _t(
        'تم حفظ نسخة PDF على جهازك، ويمكنك الوصول إليها من مدير الملفات.',
        'Your PDF copy was saved on this device and is available from your file manager.',
      );
  String get downloadFailedTitle => _t('تعذّر تحميل الملف', 'Download failed');
  String get readActionFailed => _t('تعذّر فتح الرواية الآن. حاول مرة أخرى.',
      'Could not open the novel right now. Please try again.');

  String get detailAbout => _t('نبذة عن الرواية', 'About this novel');
  String get detailSimilar => _t('روايات مشابهة', 'Similar novels');
  String get byAuthorPrefix => _t('بقلم', 'by');
  String get backTooltip => _t('رجوع', 'Back');

  String get readerLoading =>
      _t('جارٍ تجهيز الصفحات...', 'Preparing the pages...');
  String get readerErrorTitle =>
      _t('تعذّر فتح الرواية', 'This novel could not be opened');
  String get readerErrorBody => _t(
        'قد يكون ملف PDF تالفاً أو غير موجود على الجهاز. جرّب إعادة المحاولة أو حمّل الرواية مرة أخرى.',
        'The PDF may be damaged or missing from this device. Try again or download the novel once more.',
      );
  String get readerMissingTitle =>
      _t('ملف الرواية غير موجود', 'The novel file is missing');
  String get readerMissingBody => _t(
        'لم نعثر على ملف PDF داخل مساحة التطبيق. اطلب من المشرف استبدال الملف.',
        'We could not find the PDF inside the app storage. Ask the admin to replace the file.',
      );
  String get readerRetry => _t('إعادة المحاولة', 'Try again');
  String get readerPrevious => _t('الصفحة السابقة', 'Previous page');
  String get readerNext => _t('الصفحة التالية', 'Next page');
  String get readerZoomIn => _t('تكبير', 'Zoom in');
  String get readerZoomOut => _t('تصغير', 'Zoom out');
  String readerPageOf(int current, int total) =>
      _t('الصفحة $current من $total', 'Page $current of $total');
  String get readerPageLabel =>
      _t('الانتقال بين الصفحات', 'Jump between pages');
  String get readerControlsLabel => _t('أدوات القراءة', 'Reading controls');

  String get adminTitle => _t('لوحة الإدارة', 'Admin panel');
  String get adminMenu => _t('خيارات اللوحة', 'Panel options');
  String get adminMenuSecurity => _t('أمان اللوحة', 'Panel security');
  String get adminMenuLock => _t('قفل اللوحة', 'Lock panel');
  String get adminLoginTitle => _t('دخول المشرف', 'Admin sign in');
  String get adminLoginBody => _t(
        'هذه المساحة مخصّصة لإدارة المكتبة ونشر الروايات. أدخل كلمة المرور الإدارية للمتابعة.',
        'This space is for managing the library and publishing novels. Enter the admin password to continue.',
      );
  String get adminOwnerNote => _t(
        'الزوّار لا يحتاجون إلى أي حساب للقراءة أو التحميل. هذه البوابة للمشرف فقط.',
        'Visitors never need an account to read or download. This gate is for the admin only.',
      );
  String get adminPasswordLabel => _t('كلمة المرور الإدارية', 'Admin password');
  String get adminPasswordHint => _t('أدخل كلمة المرور', 'Enter your password');
  String get showPassword => _t('إظهار كلمة المرور', 'Show password');
  String get hidePassword => _t('إخفاء كلمة المرور', 'Hide password');
  String get adminUnlock => _t('فتح لوحة الإدارة', 'Unlock admin panel');
  String get adminUnlocking => _t('جارٍ التحقق...', 'Checking...');
  String get adminPasswordRequired =>
      _t('أدخل كلمة المرور أولاً.', 'Enter the password first.');
  String get adminWrongPassword => _t('كلمة المرور غير صحيحة. حاول مرة أخرى.',
      'That password is not correct. Please try again.');
  String get adminLoginFailed => _t('تعذّر التحقق الآن. حاول مرة أخرى.',
      'Could not verify right now. Please try again.');
  String get adminDefaultPasswordHint => _t(
        'كلمة المرور الافتراضية: riwaq-admin. يمكنك تغييرها من أمان اللوحة بعد الدخول.',
        'Default password: riwaq-admin. You can change it from Panel security after signing in.',
      );
  String get adminPanelSubtitle => _t(
      'انشر رواياتك وتابع أرقام المكتبة من مكان واحد.',
      'Publish your novels and follow the library numbers in one place.');
  String get statTotal => _t('إجمالي الروايات', 'Total novels');
  String get statPublished => _t('منشورة', 'Published');
  String get statDrafts => _t('مسودات', 'Drafts');
  String get statReads => _t('قراءة', 'Reads');
  String get statDownloads => _t('تحميل', 'Downloads');
  String get adminShelfTitle => _t('روايات المكتبة', 'Library novels');
  String get filterAll => _t('الكل', 'All');
  String get filterPublished => _t('منشورة', 'Published');
  String get filterDrafts => _t('مسودات', 'Drafts');
  String get adminEmptyTitle => _t('لا توجد روايات بعد', 'No novels yet');
  String get adminEmptyBody => _t(
        'ابدأ بنشر أول رواية من زر الإضافة في الأسفل، وستظهر فوراً للزوّار.',
        'Publish your first novel with the add button below and it will appear to visitors right away.',
      );
  String get adminFilterEmpty =>
      _t('لا توجد روايات ضمن هذا الاختيار.', 'No novels match this filter.');
  String get addNovel => _t('إضافة رواية جديدة', 'Add a new novel');
  String get statusPublished => _t('منشورة', 'Published');
  String get statusDraft => _t('مسودة', 'Draft');
  String get menuEdit => _t('تعديل الرواية', 'Edit novel');
  String get menuPublish => _t('نشر الرواية', 'Publish novel');
  String get menuUnpublish => _t('إلغاء النشر', 'Unpublish novel');
  String get menuDelete => _t('حذف الرواية', 'Delete novel');
  String get moreActions => _t('خيارات الرواية', 'Novel options');
  String get publishedToast =>
      _t('تم نشر الرواية للزوّار.', 'The novel is now published for visitors.');
  String get draftToast =>
      _t('تم حفظ الرواية كمسودة.', 'The novel was saved as a draft.');
  String get lockedToast =>
      _t('تم قفل لوحة الإدارة.', 'The admin panel is locked.');
  String get deleteTitle => _t('حذف الرواية؟', 'Delete this novel?');
  String deleteBody(String title) => _t(
        'سيتم حذف «$title» وملف PDF والغلاف نهائياً. لا يمكن التراجع عن هذا الإجراء.',
        '“$title”, its PDF, and its cover will be permanently deleted. This cannot be undone.',
      );
  String get cancel => _t('إلغاء', 'Cancel');
  String get delete => _t('حذف', 'Delete');
  String get deletedToast =>
      _t('تم حذف الرواية وملفاتها.', 'The novel and its files were deleted.');

  String get securityTitle => _t('أمان لوحة الإدارة', 'Admin panel security');
  String get securityBody => _t(
        'غيّر كلمة المرور الافتراضية إلى كلمة خاصة بك. لا يعرفها أحد غيرك.',
        'Replace the default password with one of your own. Nobody else needs to know it.',
      );
  String get currentPassword => _t('كلمة المرور الحالية', 'Current password');
  String get newPassword => _t('كلمة المرور الجديدة', 'New password');
  String get newPasswordHint => _t('8 أحرف على الأقل', 'At least 8 characters');
  String get confirmPassword =>
      _t('تأكيد كلمة المرور الجديدة', 'Confirm new password');
  String get confirmPasswordHint =>
      _t('أعد كتابة كلمة المرور الجديدة', 'Repeat the new password');
  String get passwordTooShort =>
      _t('اجعل كلمة المرور 8 أحرف على الأقل.', 'Use at least 8 characters.');
  String get passwordsDoNotMatch => _t('كلمتا المرور الجديدتان غير متطابقتين.',
      'The new passwords do not match.');
  String get currentPasswordWrong => _t(
      'كلمة المرور الحالية غير صحيحة.', 'The current password is not correct.');
  String get savePassword => _t('حفظ كلمة المرور', 'Save password');
  String get savingPassword => _t('جارٍ الحفظ...', 'Saving...');
  String get passwordChangedToast =>
      _t('تم تغيير كلمة المرور الإدارية.', 'The admin password was changed.');
  String get close => _t('إغلاق', 'Close');

  String get formNewTitle => _t('رواية جديدة', 'New novel');
  String get formEditTitle => _t('تعديل الرواية', 'Edit novel');
  String get formCoverTitle => _t('غلاف الرواية', 'Novel cover');
  String get formCoverPick => _t('اختيار صورة الغلاف', 'Choose cover image');
  String get formCoverReplace => _t('استبدال الغلاف', 'Replace cover');
  String get formCoverRemove => _t('إزالة الغلاف', 'Remove cover');
  String get formCoverHint => _t(
        'JPG أو PNG أو WebP. إن تركته فارغاً سنصمّم غلافاً أنيقاً تلقائياً.',
        'JPG, PNG, or WebP. Leave it empty and we will craft an elegant automatic cover.',
      );
  String get formDetailsTitle => _t('تفاصيل الرواية', 'Novel details');
  String get titleLabel => _t('عنوان الرواية', 'Novel title');
  String get titleHint =>
      _t('مثال: ظلّ الريح', 'For example: The Shadow of the Wind');
  String get authorLabel => _t('اسم الكاتب', 'Author name');
  String get authorHint => _t('اسم الكاتب كما يظهر على الغلاف',
      'The author name as it appears on the cover');
  String get genreLabel => _t('التصنيف', 'Genre');
  String get pagesLabel => _t('عدد الصفحات (اختياري)', 'Page count (optional)');
  String get pagesHint => _t('مثال: 248', 'For example: 248');
  String get pagesInvalid => _t('أدخل عدداً صحيحاً من 1 إلى 10000.',
      'Enter a whole number from 1 to 10000.');
  String get descriptionLabel => _t('نبذة تعريفية', 'Description');
  String get descriptionHint => _t(
        'عرّف القارئ بالرواية في بضعة أسطر...',
        'Introduce the novel to readers in a few lines...',
      );
  String get pdfFieldTitle => _t('ملف الرواية PDF', 'Novel PDF file');
  String get pdfPick => _t('اختيار ملف PDF', 'Choose PDF file');
  String get pdfReplace => _t('استبدال الملف', 'Replace file');
  String get pdfNoFile => _t('لم يُختر ملف بعد', 'No file selected yet');
  String get pdfCurrentFile => _t('الملف الحالي', 'Current file');
  String get pdfNewFile => _t('الملف الجديد', 'New file');
  String get pdfHint => _t('ملف PDF واحد كامل، بحد أقصى 160 ميجابايت.',
      'One complete PDF file, up to 160 MB.');
  String get publishLabel =>
      _t('نشر الرواية للزوّار', 'Publish the novel for visitors');
  String get publishHint => _t(
        'إن ألغيت النشر ستبقى الرواية في مسودات لوحة الإدارة فقط.',
        'When unpublished, the novel stays in the admin drafts only.',
      );
  String get saveNovel => _t('حفظ الرواية', 'Save novel');
  String get savingNovel => _t('جارٍ الحفظ...', 'Saving...');
  String get titleRequired =>
      _t('عنوان الرواية مطلوب.', 'A title is required.');
  String get titleTooShort =>
      _t('اكتب عنواناً من حرفين على الأقل.', 'Use at least 2 characters.');
  String get titleTooLong =>
      _t('العنوان أطول من 120 حرفاً.', 'Keep the title under 120 characters.');
  String get authorRequired =>
      _t('اسم الكاتب مطلوب.', 'An author name is required.');
  String get authorTooShort =>
      _t('اكتب اسم كاتب من حرفين على الأقل.', 'Use at least 2 characters.');
  String get authorTooLong => _t('اسم الكاتب أطول من 80 حرفاً.',
      'Keep the author name under 80 characters.');
  String get descriptionRequired =>
      _t('النبذة التعريفية مطلوبة.', 'A description is required.');
  String get descriptionTooShort =>
      _t('اكتب نبذة من 10 أحرف على الأقل.', 'Write at least 10 characters.');
  String get descriptionTooLong => _t('النبذة أطول من 2000 حرف.',
      'Keep the description under 2000 characters.');
  String get pdfRequired =>
      _t('اختر ملف PDF للرواية.', 'Choose a PDF file for the novel.');
  String get coverRemoveHint => _t('ستتم إزالة الغلاف الحالي عند الحفظ.',
      'The current cover will be removed when you save.');
  String get novelSavedToast =>
      _t('تم حفظ الرواية بنجاح.', 'The novel was saved successfully.');

  String get initErrorTitle =>
      _t('تعذّر فتح المكتبة', 'The library could not be opened');
  String get initErrorBody => _t(
        'حدث خطأ أثناء تجهيز قاعدة البيانات وملفات المكتبة. حاول مرة أخرى.',
        'Something went wrong while preparing the library database and files. Please try again.',
      );
  String get retry => _t('إعادة المحاولة', 'Try again');
  String get operationFailed => _t('تعذّر إتمام العملية. حاول مرة أخرى.',
      'That could not be completed. Please try again.');

  String categoryLabel(BookCategory category) {
    return switch (category) {
      BookCategory.novel => _t('رواية', 'Novel'),
      BookCategory.shortStories => _t('قصص قصيرة', 'Short stories'),
      BookCategory.poetry => _t('شعر', 'Poetry'),
      BookCategory.history => _t('تاريخ', 'History'),
      BookCategory.philosophy => _t('فلسفة', 'Philosophy'),
      BookCategory.selfGrowth => _t('تطوير الذات', 'Self growth'),
      BookCategory.sciFi => _t('خيال علمي', 'Sci-fi'),
      BookCategory.mystery => _t('غموض وتشويق', 'Mystery'),
      BookCategory.other => _t('أخرى', 'Other'),
    };
  }

  String describeLibraryError(Object error) {
    if (error is! LibraryException) return operationFailed;
    return switch (error.code) {
      LibraryErrorCode.invalidDraft => _t(
          'راجع الحقول المطلوبة ثم حاول مرة أخرى.',
          'Please review the required fields and try again.',
        ),
      LibraryErrorCode.invalidPdf => _t(
          'الملف المختار ليس ملف PDF صالحاً.',
          'The selected file is not a valid PDF.',
        ),
      LibraryErrorCode.invalidCover => _t(
          'صورة الغلاف يجب أن تكون JPG أو PNG أو WebP صالحة.',
          'The cover must be a valid JPG, PNG, or WebP image.',
        ),
      LibraryErrorCode.fileTooLarge => _t(
          'حجم الملف أكبر من الحد المسموح.',
          'The file is larger than the allowed limit.',
        ),
      LibraryErrorCode.sourceMissing => _t(
          'تعذّر العثور على الملف المختار. اختره مرة أخرى.',
          'The selected file could not be found. Please choose it again.',
        ),
      LibraryErrorCode.saveFailed => _t(
          'تعذّر حفظ الملفات. حاول مرة أخرى.',
          'The files could not be saved. Please try again.',
        ),
      LibraryErrorCode.notFound => _t(
          'لم نعد نجد هذه الرواية. حدّث الصفحة وحاول مرة أخرى.',
          'This novel could not be found. Refresh and try again.',
        ),
      LibraryErrorCode.passwordTooShort => passwordTooShort,
      LibraryErrorCode.notInitialized => _t(
          'المكتبة غير جاهزة بعد. حاول بعد لحظات.',
          'The library is not ready yet. Please try again in a moment.',
        ),
      LibraryErrorCode.exportFailed => _t(
          'تعذّر حفظ نسخة PDF. تحقّق من المساحة المتاحة وحاول مرة أخرى.',
          'The PDF copy could not be saved. Check your available storage and try again.',
        ),
    };
  }
}

class _AppStringsDelegate extends LocalizationsDelegate<AppStrings> {
  const _AppStringsDelegate();

  @override
  bool isSupported(Locale locale) =>
      locale.languageCode == 'ar' || locale.languageCode == 'en';

  @override
  Future<AppStrings> load(Locale locale) {
    return SynchronousFuture<AppStrings>(AppStrings(locale.languageCode));
  }

  @override
  bool shouldReload(covariant LocalizationsDelegate<AppStrings> old) => false;
}
