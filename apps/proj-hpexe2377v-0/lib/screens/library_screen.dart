import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/reader_document.dart';
import '../state/reader_controller.dart';
import '../utils/arabic_format.dart';
import '../widgets/document_card.dart';
import '../widgets/import_flow.dart';

enum _LibraryFilter { all, reading, completed }

class LibraryScreen extends StatefulWidget {
  const LibraryScreen({super.key, required this.controller});

  final ReaderController controller;

  @override
  State<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends State<LibraryScreen> {
  final TextEditingController _searchController = TextEditingController();
  _LibraryFilter _filter = _LibraryFilter.all;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _openImport() async {
    FocusScope.of(context).unfocus();
    HapticFeedback.selectionClick();
    await startImportFlow(context, widget.controller);
  }

  void _openDocument(ReaderDocument document) {
    HapticFeedback.selectionClick();
    FocusScope.of(context).unfocus();
    widget.controller.openDocument(document.id);
  }

  void _removeDocument(ReaderDocument document) {
    final controller = widget.controller;
    final index = controller.documents.indexWhere(
      (item) => item.id == document.id,
    );
    if (index == -1) return;
    HapticFeedback.lightImpact();
    controller.removeDocument(document.id);
    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        content: Text('أُزيل «${document.title}» من مكتبتك'),
        action: SnackBarAction(
          label: 'تراجع',
          onPressed: () {
            HapticFeedback.selectionClick();
            controller.insertDocument(document, index);
          },
        ),
      ),
    );
  }

  void _clearFilters() {
    FocusScope.of(context).unfocus();
    _searchController.clear();
    setState(() => _filter = _LibraryFilter.all);
  }

  bool _matchesFilter(ReaderDocument document) {
    switch (_filter) {
      case _LibraryFilter.all:
        return true;
      case _LibraryFilter.reading:
        return !document.isCompleted;
      case _LibraryFilter.completed:
        return document.isCompleted;
    }
  }

  bool _matchesQuery(ReaderDocument document, String query) {
    if (query.isEmpty) return true;
    return document.title.toLowerCase().contains(query) ||
        document.author.toLowerCase().contains(query) ||
        document.category.toLowerCase().contains(query);
  }

  @override
  Widget build(BuildContext context) {
    final controller = widget.controller;
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final theme = Theme.of(context);
        final scheme = theme.colorScheme;
        final documents = controller.documents;
        final query = _searchController.text.trim().toLowerCase();
        final filtered = documents
            .where(
              (document) =>
                  _matchesFilter(document) && _matchesQuery(document, query),
            )
            .toList(growable: false);
        final showingAll = query.isEmpty && _filter == _LibraryFilter.all;
        final isDark = theme.brightness == Brightness.dark;

        return CustomScrollView(
          primary: false,
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          slivers: <Widget>[
            SliverAppBar.large(
              pinned: true,
              automaticallyImplyLeading: false,
              title: const Text('قارئي المريح'),
              actions: <Widget>[
                IconButton(
                  tooltip: isDark
                      ? 'التبديل إلى المظهر الفاتح'
                      : 'التبديل إلى المظهر الداكن',
                  icon: Icon(
                    isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
                  ),
                  onPressed: () {
                    HapticFeedback.selectionClick();
                    controller.toggleAppearance(theme.brightness);
                  },
                ),
                const SizedBox(width: 4),
              ],
            ),
            SliverToBoxAdapter(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 840),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 28),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        _HeroPanel(controller: controller),
                        const SizedBox(height: 20),
                        if (documents.isEmpty)
                          _EmptyLibrary(onAdd: _openImport)
                        else ...<Widget>[
                          TextField(
                            controller: _searchController,
                            onChanged: (_) => setState(() {}),
                            textInputAction: TextInputAction.search,
                            decoration: InputDecoration(
                              hintText: 'ابحث في مكتبتك',
                              prefixIcon: const Icon(Icons.search_rounded),
                              suffixIcon: _searchController.text.isEmpty
                                  ? null
                                  : IconButton(
                                      tooltip: 'مسح البحث',
                                      icon: const Icon(Icons.close_rounded),
                                      onPressed: () {
                                        _searchController.clear();
                                        setState(() {});
                                      },
                                    ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            clipBehavior: Clip.none,
                            child: Row(
                              children: <Widget>[
                                _FilterPill(
                                  label: 'الكل',
                                  count: documents.length,
                                  selected: _filter == _LibraryFilter.all,
                                  onTap: () => setState(
                                    () => _filter = _LibraryFilter.all,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                _FilterPill(
                                  label: 'قيد القراءة',
                                  count: documents
                                      .where(
                                          (document) => !document.isCompleted)
                                      .length,
                                  selected: _filter == _LibraryFilter.reading,
                                  onTap: () => setState(
                                    () => _filter = _LibraryFilter.reading,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                _FilterPill(
                                  label: 'مكتملة',
                                  count: documents
                                      .where((document) => document.isCompleted)
                                      .length,
                                  selected: _filter == _LibraryFilter.completed,
                                  onTap: () => setState(
                                    () => _filter = _LibraryFilter.completed,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 22),
                          Wrap(
                            alignment: WrapAlignment.spaceBetween,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            spacing: 12,
                            runSpacing: 10,
                            children: <Widget>[
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  Text(
                                    'مكتبتك',
                                    style: theme.textTheme.titleLarge,
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    showingAll
                                        ? '${filesCountLabel(documents.length)} في مكتبتك'
                                        : 'عرض ${filtered.length} من أصل ${documents.length}',
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      color: scheme.onSurfaceVariant,
                                    ),
                                  ),
                                ],
                              ),
                              FilledButton.icon(
                                onPressed: _openImport,
                                icon: const Icon(Icons.add_rounded),
                                label: const Text('إضافة ملف'),
                              ),
                            ],
                          ),
                          const SizedBox(height: 14),
                          if (filtered.isEmpty)
                            _NoResults(onClear: _clearFilters)
                          else
                            for (final document in filtered)
                              Padding(
                                padding: const EdgeInsets.only(bottom: 12),
                                child: DocumentCard(
                                  document: document,
                                  onOpen: () => _openDocument(document),
                                  onRemove: () => _removeDocument(document),
                                ),
                              ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _HeroPanel extends StatelessWidget {
  const _HeroPanel({required this.controller});

  final ReaderController controller;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final onHero = scheme.onPrimaryContainer;
    final documents = controller.documents;
    final totalPages = documents.fold<int>(
      0,
      (total, document) => total + document.pageCount,
    );
    final totalMinutes = documents.fold<int>(
      0,
      (total, document) => total + document.estimatedMinutes,
    );
    final gradientEnd = Color.lerp(
      scheme.primaryContainer,
      scheme.tertiaryContainer,
      0.55,
    )!;

    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        gradient: LinearGradient(
          colors: <Color>[scheme.primaryContainer, gradientEnd],
          begin: AlignmentDirectional.topStart,
          end: AlignmentDirectional.bottomEnd,
        ),
      ),
      child: Stack(
        children: <Widget>[
          Positioned(
            top: -52,
            left: -38,
            child: Container(
              width: 164,
              height: 164,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: onHero.withValues(alpha: 0.07),
              ),
            ),
          ),
          Positioned(
            bottom: -64,
            right: -28,
            child: Container(
              width: 152,
              height: 152,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: onHero.withValues(alpha: 0.06),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: onHero.withValues(alpha: 0.09),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Icon(Icons.spa_rounded, size: 16, color: onHero),
                      const SizedBox(width: 6),
                      Text(
                        'مساحتك الهادئة',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: onHero,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  'اقرأ بهدوء،\nوتأمّل أعمق.',
                  style: theme.textTheme.headlineMedium?.copyWith(
                    color: onHero,
                    fontWeight: FontWeight.w800,
                    height: 1.3,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'حوّل ملفات PDF إلى نص مريح للعين، وتابع قراءتك من حيث توقفت.',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: onHero.withValues(alpha: 0.86),
                    height: 1.65,
                  ),
                ),
                const SizedBox(height: 22),
                Wrap(
                  spacing: 28,
                  runSpacing: 14,
                  children: <Widget>[
                    _HeroStat(value: '${documents.length}', label: 'ملفاتك'),
                    _HeroStat(value: '$totalPages', label: 'صفحاتك'),
                    _HeroStat(value: '$totalMinutes', label: 'دقائق القراءة'),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _HeroStat extends StatelessWidget {
  const _HeroStat({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final onHero = theme.colorScheme.onPrimaryContainer;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Text(
          value,
          style: theme.textTheme.headlineSmall?.copyWith(
            color: onHero,
            fontWeight: FontWeight.w800,
            height: 1.2,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: theme.textTheme.labelSmall?.copyWith(
            color: onHero.withValues(alpha: 0.82),
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

class _FilterPill extends StatelessWidget {
  const _FilterPill({
    required this.label,
    required this.count,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final int count;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return FilterChip(
      selected: selected,
      showCheckmark: false,
      onSelected: (_) {
        HapticFeedback.selectionClick();
        onTap();
      },
      selectedColor: scheme.secondaryContainer,
      backgroundColor: scheme.surfaceContainerHigh,
      side: BorderSide.none,
      shape: const StadiumBorder(),
      label: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Text(label),
          const SizedBox(width: 6),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
            decoration: BoxDecoration(
              color: selected
                  ? scheme.onSecondaryContainer.withValues(alpha: 0.12)
                  : scheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              '$count',
              style: theme.textTheme.labelSmall?.copyWith(
                color: selected
                    ? scheme.onSecondaryContainer
                    : scheme.onSurfaceVariant,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
      labelStyle: theme.textTheme.labelLarge?.copyWith(
        color: selected ? scheme.onSecondaryContainer : scheme.onSurface,
        fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
      ),
    );
  }
}

class _EmptyLibrary extends StatelessWidget {
  const _EmptyLibrary({required this.onAdd});

  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 36),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        children: <Widget>[
          Container(
            width: 96,
            height: 96,
            decoration: BoxDecoration(
              color: scheme.primaryContainer,
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.auto_stories_rounded,
              size: 42,
              color: scheme.onPrimaryContainer,
            ),
          ),
          const SizedBox(height: 20),
          Text(
            'مكتبتك تنتظر أول ملف',
            textAlign: TextAlign.center,
            style: theme.textTheme.titleLarge,
          ),
          const SizedBox(height: 8),
          Text(
            'اختر ملف PDF من جهازك أو جرّب ملفاً تجريبياً، وسنحوّله إلى نص مريح للقراءة.',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 22),
          FilledButton.icon(
            onPressed: onAdd,
            icon: const Icon(Icons.add_rounded),
            label: const Text('أضف أول ملف'),
          ),
        ],
      ),
    );
  }
}

class _NoResults extends StatelessWidget {
  const _NoResults({required this.onClear});

  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 32),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        children: <Widget>[
          Container(
            width: 84,
            height: 84,
            decoration: BoxDecoration(
              color: scheme.surfaceContainerHigh,
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.search_off_rounded,
              size: 38,
              color: scheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'لا توجد نتائج مطابقة',
            textAlign: TextAlign.center,
            style: theme.textTheme.titleLarge,
          ),
          const SizedBox(height: 8),
          Text(
            'جرّب كلمة أخرى أو غيّر التصفية لتجد ما تبحث عنه.',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 18),
          OutlinedButton.icon(
            onPressed: () {
              HapticFeedback.selectionClick();
              onClear();
            },
            icon: const Icon(Icons.filter_alt_off_rounded, size: 20),
            label: const Text('مسح البحث والتصفية'),
          ),
        ],
      ),
    );
  }
}
