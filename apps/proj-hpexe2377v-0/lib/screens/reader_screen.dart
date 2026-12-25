import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/reader_document.dart';
import '../models/reading_preferences.dart';
import '../state/reader_controller.dart';
import '../theme/reader_palette.dart';
import '../utils/arabic_format.dart';
import '../widgets/app_sheet.dart';
import '../widgets/reading_controls.dart';

enum _BlockKind { title, subtitle, heading, paragraph }

class ReaderScreen extends StatefulWidget {
  const ReaderScreen({super.key, required this.controller});

  final ReaderController controller;

  @override
  State<ReaderScreen> createState() => _ReaderScreenState();
}

class _ReaderScreenState extends State<ReaderScreen> {
  final ScrollController _scrollController = ScrollController();
  String? _lastDocumentId;
  int? _lastPage;

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _syncScrollPosition(String documentId, int pageIndex) {
    if (_lastDocumentId == documentId && _lastPage == pageIndex) return;
    _lastDocumentId = documentId;
    _lastPage = pageIndex;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _scrollController.hasClients) {
        _scrollController.jumpTo(0);
      }
    });
  }

  Future<void> _openReadingSettings() async {
    final controller = widget.controller;
    await showAppSheet<void>(
      context: context,
      initialSize: 0.84,
      minSize: 0.56,
      maxSize: 0.96,
      builder: (sheetContext, scrollController) {
        return ListenableBuilder(
          listenable: controller,
          builder: (context, _) {
            final theme = Theme.of(context);
            final scheme = theme.colorScheme;
            return ListView(
              controller: scrollController,
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
              children: <Widget>[
                const SheetHandle(),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: scheme.primaryContainer,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Icon(
                        Icons.format_size_rounded,
                        color: scheme.onPrimaryContainer,
                        size: 26,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            'راحة القراءة',
                            style: theme.textTheme.titleLarge,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'اضبط الخط ولون الصفحة كما يريح عينيك.',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                ReadingControls(
                  preferences: controller.preferences,
                  onChanged: controller.updatePreferences,
                ),
                const SizedBox(height: 16),
                FilledButton.icon(
                  onPressed: () {
                    HapticFeedback.selectionClick();
                    Navigator.of(sheetContext).pop();
                  },
                  icon: const Icon(Icons.check_rounded),
                  label: const Text('تم'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Future<void> _finishReading(ReaderDocument document) async {
    final controller = widget.controller;
    HapticFeedback.mediumImpact();
    controller.markCompleted(document.id);
    if (!mounted) return;
    await showAppSheet<void>(
      context: context,
      initialSize: 0.6,
      minSize: 0.5,
      maxSize: 0.88,
      builder: (sheetContext, scrollController) {
        final theme = Theme.of(sheetContext);
        final scheme = theme.colorScheme;
        return SingleChildScrollView(
          controller: scrollController,
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              const SheetHandle(),
              const SizedBox(height: 8),
              Center(
                child: Container(
                  width: 84,
                  height: 84,
                  decoration: BoxDecoration(
                    color: scheme.primaryContainer,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.auto_awesome_rounded,
                    size: 38,
                    color: scheme.onPrimaryContainer,
                  ),
                ),
              ),
              const SizedBox(height: 18),
              Text(
                'أحسنت! أتممت القراءة',
                textAlign: TextAlign.center,
                style: theme.textTheme.titleLarge,
              ),
              const SizedBox(height: 8),
              Text(
                'أنهيت «${document.title}». خذ لحظة هادئة لتلاحظ ما بقي معك من هذه الصفحات.',
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 20),
              Row(
                children: <Widget>[
                  Expanded(
                    child: _SummaryTile(
                      icon: Icons.menu_book_rounded,
                      label: pagesCountLabel(document.pageCount),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _SummaryTile(
                      icon: Icons.schedule_rounded,
                      label:
                          '${minutesLabel(document.estimatedMinutes)} تقريباً',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              FilledButton.icon(
                onPressed: () {
                  HapticFeedback.selectionClick();
                  Navigator.of(sheetContext).pop();
                  controller.setTab(0);
                },
                icon: const Icon(Icons.local_library_rounded),
                label: const Text('العودة إلى المكتبة'),
              ),
              const SizedBox(height: 6),
              TextButton(
                onPressed: () => Navigator.of(sheetContext).pop(),
                child: const Text('البقاء في القارئ'),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = widget.controller;
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final document = controller.activeDocument;
        if (document == null) {
          return _EmptyReader(onBrowse: () => controller.setTab(0));
        }
        final theme = Theme.of(context);
        final preferences = controller.preferences;
        final palette = ReaderPalette.resolve(
          preferences.tone,
          theme.brightness,
        );
        final pageIndex = document.pageCount == 0
            ? 0
            : document.currentPage.clamp(0, document.pageCount - 1).toInt();
        final isLast = pageIndex >= document.pageCount - 1;
        final isBookmarked = document.bookmarkedPages.contains(pageIndex);
        _syncScrollPosition(document.id, pageIndex);
        final pageText =
            document.pageCount == 0 ? '' : document.pages[pageIndex];
        final paragraphs = _splitParagraphs(pageText);

        return Scaffold(
          backgroundColor: palette.background,
          appBar: AppBar(
            backgroundColor: palette.background,
            foregroundColor: palette.foreground,
            surfaceTintColor: Colors.transparent,
            scrolledUnderElevation: 0,
            elevation: 0,
            systemOverlayStyle: palette.isDark
                ? SystemUiOverlayStyle.light
                : SystemUiOverlayStyle.dark,
            title: Text(
              document.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: palette.foreground,
                fontWeight: FontWeight.w700,
                fontSize: 18,
              ),
            ),
            actions: <Widget>[
              IconButton(
                tooltip: isBookmarked
                    ? 'إزالة الصفحة من المحفوظات'
                    : 'احفظ هذه الصفحة',
                icon: Icon(
                  isBookmarked
                      ? Icons.bookmark_rounded
                      : Icons.bookmark_border_rounded,
                  color: isBookmarked ? palette.accent : palette.foreground,
                ),
                onPressed: () {
                  HapticFeedback.selectionClick();
                  controller.toggleBookmark(document.id, pageIndex);
                },
              ),
              IconButton(
                tooltip: 'راحة القراءة',
                icon: Icon(
                  Icons.format_size_rounded,
                  color: palette.foreground,
                ),
                onPressed: _openReadingSettings,
              ),
              const SizedBox(width: 4),
            ],
            bottom: PreferredSize(
              preferredSize: const Size.fromHeight(4),
              child: LinearProgressIndicator(
                value: document.progress,
                minHeight: 4,
                backgroundColor: palette.chip,
                color: palette.accent,
                semanticsLabel: 'تقدم القراءة',
                semanticsValue: percentSemanticsValue(document.progress),
              ),
            ),
          ),
          body: Column(
            children: <Widget>[
              Expanded(
                child: SingleChildScrollView(
                  controller: _scrollController,
                  padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 680),
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 260),
                        switchInCurve: Curves.easeOutCubic,
                        switchOutCurve: Curves.easeInCubic,
                        transitionBuilder: (child, animation) {
                          final slide = Tween<Offset>(
                            begin: const Offset(0.025, 0),
                            end: Offset.zero,
                          ).animate(animation);
                          return FadeTransition(
                            opacity: animation,
                            child: SlideTransition(
                              position: slide,
                              child: child,
                            ),
                          );
                        },
                        child: Column(
                          key: ValueKey<String>(
                            '${document.id}-$pageIndex',
                          ),
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: <Widget>[
                            Wrap(
                              alignment: WrapAlignment.center,
                              spacing: 8,
                              runSpacing: 8,
                              children: <Widget>[
                                _PageChip(
                                  icon: Icons.menu_book_rounded,
                                  label: document.pageCount == 0
                                      ? 'لا توجد صفحات'
                                      : 'الصفحة ${pageIndex + 1} من ${document.pageCount}',
                                  palette: palette,
                                ),
                                if (document.isCompleted)
                                  _PageChip(
                                    icon: Icons.task_alt_rounded,
                                    label: 'مكتمل',
                                    palette: palette,
                                  )
                                else
                                  _PageChip(
                                    icon: Icons.schedule_rounded,
                                    label:
                                        'متبقٍ ${minutesLabel(document.remainingMinutes)}',
                                    palette: palette,
                                  ),
                                if (isBookmarked)
                                  _PageChip(
                                    icon: Icons.bookmark_rounded,
                                    label: 'محفوظة',
                                    palette: palette,
                                  ),
                              ],
                            ),
                            const SizedBox(height: 24),
                            if (paragraphs.isEmpty)
                              _EmptyPage(palette: palette)
                            else
                              ..._buildBlocks(
                                paragraphs,
                                palette: palette,
                                preferences: preferences,
                                isFirstPage: pageIndex == 0,
                              ),
                            const SizedBox(height: 6),
                            _PageOrnament(palette: palette),
                            const SizedBox(height: 22),
                            if (isLast)
                              _CompletionNote(
                                palette: palette,
                                isCompleted: document.isCompleted,
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              _ReaderFooter(
                palette: palette,
                pageIndex: pageIndex,
                isLast: isLast,
                isCompleted: document.isCompleted,
                onPrevious: () {
                  HapticFeedback.selectionClick();
                  controller.goToPage(document.id, pageIndex - 1);
                },
                onNext: () {
                  HapticFeedback.selectionClick();
                  controller.goToPage(document.id, pageIndex + 1);
                },
                onFinish: () => _finishReading(document),
              ),
            ],
          ),
        );
      },
    );
  }

  List<String> _splitParagraphs(String pageText) {
    return pageText
        .split(RegExp(r'\n\s*\n'))
        .map((paragraph) => paragraph.trim())
        .where((paragraph) => paragraph.isNotEmpty)
        .toList(growable: false);
  }

  List<Widget> _buildBlocks(
    List<String> paragraphs, {
    required ReaderPalette palette,
    required ReadingPreferences preferences,
    required bool isFirstPage,
  }) {
    final widgets = <Widget>[];
    for (var index = 0; index < paragraphs.length; index++) {
      final text = paragraphs[index];
      final kind = _classify(text, index, isFirstPage);
      final isRtl = RegExp(r'[\u0600-\u06FF]').hasMatch(text);
      final direction = isRtl ? TextDirection.rtl : TextDirection.ltr;

      switch (kind) {
        case _BlockKind.title:
          widgets.add(
            Text(
              text,
              textDirection: direction,
              textAlign: TextAlign.start,
              style: TextStyle(
                color: palette.foreground,
                fontSize: preferences.fontSize + 12,
                fontWeight: FontWeight.w800,
                height: 1.35,
                letterSpacing: 0,
              ),
            ),
          );
          widgets.add(const SizedBox(height: 16));
          widgets.add(
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: Container(
                width: 46,
                height: 4,
                decoration: BoxDecoration(
                  color: palette.accent,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
          );
          widgets.add(const SizedBox(height: 20));
        case _BlockKind.subtitle:
          widgets.add(
            Padding(
              padding: const EdgeInsets.only(bottom: 26),
              child: Text(
                text,
                textDirection: direction,
                textAlign: TextAlign.start,
                style: TextStyle(
                  color: palette.muted,
                  fontSize: (preferences.fontSize - 2).clamp(15, 26).toDouble(),
                  fontWeight: FontWeight.w500,
                  height: 1.65,
                  letterSpacing: 0,
                ),
              ),
            ),
          );
        case _BlockKind.heading:
          widgets.add(
            Padding(
              padding: const EdgeInsets.only(bottom: 22),
              child: Text(
                text,
                textDirection: direction,
                textAlign: TextAlign.start,
                style: TextStyle(
                  color: palette.accent,
                  fontSize: preferences.fontSize + 2,
                  fontWeight: FontWeight.w700,
                  height: 1.5,
                  letterSpacing: 0,
                ),
              ),
            ),
          );
        case _BlockKind.paragraph:
          widgets.add(
            Padding(
              padding: const EdgeInsets.only(bottom: 24),
              child: Text(
                text,
                textDirection: direction,
                textAlign: TextAlign.start,
                style: TextStyle(
                  color: palette.foreground,
                  fontSize: preferences.fontSize,
                  fontWeight: FontWeight.w400,
                  height: preferences.lineHeight,
                  letterSpacing: 0.1,
                ),
              ),
            ),
          );
      }
    }
    return widgets;
  }

  _BlockKind _classify(String text, int index, bool isFirstPage) {
    final looksLikeHeading = text.length <= 56 &&
        !RegExp(r'[.!؟?…]$').hasMatch(text) &&
        !RegExp(r'^(?:[-•*]|\d+[.)])\s').hasMatch(text);
    if (!looksLikeHeading) return _BlockKind.paragraph;
    if (isFirstPage && index == 0) return _BlockKind.title;
    if (isFirstPage && index == 1 && text.length <= 64) {
      return _BlockKind.subtitle;
    }
    return _BlockKind.heading;
  }
}

class _PageChip extends StatelessWidget {
  const _PageChip({
    required this.icon,
    required this.label,
    required this.palette,
  });

  final IconData icon;
  final String label;
  final ReaderPalette palette;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: palette.chip,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(icon, size: 15, color: palette.accent),
          const SizedBox(width: 6),
          Text(
            label,
            style: theme.textTheme.labelSmall?.copyWith(
              color: palette.foreground,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _PageOrnament extends StatelessWidget {
  const _PageOrnament({required this.palette});

  final ReaderPalette palette;

  @override
  Widget build(BuildContext context) {
    final dot = palette.muted.withValues(alpha: 0.5);
    return Center(
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Container(
            width: 5,
            height: 5,
            decoration: BoxDecoration(color: dot, shape: BoxShape.circle),
          ),
          const SizedBox(width: 8),
          Container(
            width: 36,
            height: 1,
            color: palette.divider,
          ),
          const SizedBox(width: 8),
          Container(
            width: 5,
            height: 5,
            decoration: BoxDecoration(color: dot, shape: BoxShape.circle),
          ),
        ],
      ),
    );
  }
}

class _EmptyPage extends StatelessWidget {
  const _EmptyPage({required this.palette});

  final ReaderPalette palette;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 36),
      decoration: BoxDecoration(
        color: palette.chip,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: <Widget>[
          Icon(Icons.notes_rounded, size: 34, color: palette.muted),
          const SizedBox(height: 12),
          Text(
            'هذه الصفحة لا تحتوي على نص قابل للقراءة.',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: palette.muted,
            ),
          ),
        ],
      ),
    );
  }
}

class _CompletionNote extends StatelessWidget {
  const _CompletionNote({required this.palette, required this.isCompleted});

  final ReaderPalette palette;
  final bool isCompleted;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: palette.chip,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Icon(
            isCompleted ? Icons.verified_rounded : Icons.spa_rounded,
            color: palette.accent,
            size: 22,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              isCompleted
                  ? 'أتممت هذا الملف سابقاً. يمكنك إعادة قراءة أي صفحة متى شئت.'
                  : 'وصلت إلى آخر صفحة. عندما تكون مستعداً، اضغط «إنهاء القراءة».',
              style: theme.textTheme.bodySmall?.copyWith(
                color: palette.foreground,
                fontSize: 14,
                height: 1.65,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ReaderFooter extends StatelessWidget {
  const _ReaderFooter({
    required this.palette,
    required this.pageIndex,
    required this.isLast,
    required this.isCompleted,
    required this.onPrevious,
    required this.onNext,
    required this.onFinish,
  });

  final ReaderPalette palette;
  final int pageIndex;
  final bool isLast;
  final bool isCompleted;
  final VoidCallback onPrevious;
  final VoidCallback onNext;
  final VoidCallback onFinish;

  @override
  Widget build(BuildContext context) {
    final labelStyle = TextStyle(
      fontWeight: FontWeight.w700,
      fontSize: 14.5,
      color: palette.onAccent,
    );
    return Container(
      decoration: BoxDecoration(
        color: palette.background,
        border: Border(top: BorderSide(color: palette.divider)),
      ),
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
      child: Row(
        children: <Widget>[
          Expanded(
            flex: 2,
            child: OutlinedButton.icon(
              onPressed: pageIndex > 0 ? onPrevious : null,
              style: OutlinedButton.styleFrom(
                foregroundColor: palette.foreground,
                side: BorderSide(color: palette.divider),
                disabledForegroundColor: palette.muted.withValues(alpha: 0.55),
                minimumSize: const Size(0, 52),
                padding: const EdgeInsets.symmetric(horizontal: 10),
                shape: const StadiumBorder(),
                textStyle: const TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 14.5,
                ),
              ),
              icon: const Icon(Icons.arrow_forward_rounded, size: 18),
              label: const Text('السابق'),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            flex: 3,
            child: FilledButton.icon(
              onPressed: isLast ? onFinish : onNext,
              style: FilledButton.styleFrom(
                backgroundColor: palette.accent,
                foregroundColor: palette.onAccent,
                minimumSize: const Size(0, 52),
                padding: const EdgeInsets.symmetric(horizontal: 10),
                shape: const StadiumBorder(),
                textStyle: labelStyle,
              ),
              icon: Icon(
                isLast
                    ? (isCompleted
                        ? Icons.check_circle_rounded
                        : Icons.check_circle_outline_rounded)
                    : Icons.arrow_back_rounded,
                size: 18,
              ),
              label: Text(
                isLast
                    ? (isCompleted ? 'تمت القراءة' : 'إنهاء القراءة')
                    : 'التالي',
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SummaryTile extends StatelessWidget {
  const _SummaryTile({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: <Widget>[
          Icon(icon, size: 20, color: scheme.primary),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              label,
              style: theme.textTheme.labelMedium?.copyWith(
                color: scheme.onSurface,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyReader extends StatelessWidget {
  const _EmptyReader({required this.onBrowse});

  final VoidCallback onBrowse;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: const Text('القارئ'),
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(32),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Container(
                  width: 104,
                  height: 104,
                  decoration: BoxDecoration(
                    color: scheme.primaryContainer,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.menu_book_rounded,
                    size: 46,
                    color: scheme.onPrimaryContainer,
                  ),
                ),
                const SizedBox(height: 24),
                Text(
                  'لا يوجد ملف مفتوح',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.headlineSmall,
                ),
                const SizedBox(height: 10),
                Text(
                  'أضف ملف PDF أو اختر كتاباً من مكتبتك لتبدأ القراءة الهادئة.',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 24),
                FilledButton.icon(
                  onPressed: () {
                    HapticFeedback.selectionClick();
                    onBrowse();
                  },
                  icon: const Icon(Icons.local_library_rounded),
                  label: const Text('تصفّح المكتبة'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
