import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/article.dart';
import '../state/app_scope.dart';
import '../theme/app_theme.dart';
import '../utils/arabic_format.dart';
import '../widgets/article_card.dart';

class ArticleScreen extends StatefulWidget {
  const ArticleScreen({super.key, required this.articleId});

  final String articleId;

  @override
  State<ArticleScreen> createState() => _ArticleScreenState();
}

class _ArticleScreenState extends State<ArticleScreen> {
  final ScrollController _scrollController = ScrollController();
  final ValueNotifier<double> _progress = ValueNotifier<double>(0);

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_handleScroll);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) {
        return;
      }
      AppScope.read(context).markRead(widget.articleId);
    });
  }

  void _handleScroll() {
    if (!_scrollController.hasClients) {
      return;
    }
    final position = _scrollController.position;
    final max = position.maxScrollExtent;
    final value = max <= 0 ? 1.0 : (position.pixels / max).clamp(0.0, 1.0);
    _progress.value = value;
  }

  @override
  void dispose() {
    _scrollController
      ..removeListener(_handleScroll)
      ..dispose();
    _progress.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final article = SampleDigest.byId(widget.articleId);
    final saved = state.isSaved(article.id);
    final reduceMotion =
        MediaQuery.maybeOf(context)?.disableAnimations ?? false;

    final systemScale = MediaQuery.textScalerOf(context).scale(100) / 100;
    final readerScaler = TextScaler.linear(systemScale * state.readerScale);
    final readerTheme = theme.copyWith(
      textTheme: theme.textTheme.apply(
        bodyColor: scheme.onSurface,
        displayColor: scheme.onSurface,
      ),
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(article.topic),
        actions: [
          IconButton(
            tooltip: 'حجم الخط',
            onPressed: () => _showTextSizeSheet(context),
            icon: const Icon(Icons.format_size_rounded),
          ),
          const SizedBox(width: AppSpace.xs),
        ],
      ),
      body: Column(
        children: [
          _ReadingProgress(progress: _progress),
          Expanded(
            child: SingleChildScrollView(
              controller: _scrollController,
              padding: const EdgeInsets.fromLTRB(
                AppSpace.xl,
                AppSpace.lg,
                AppSpace.xl,
                AppSpace.xxl,
              ),
              child: MediaQuery(
                data: MediaQuery.of(context).copyWith(textScaler: readerScaler),
                child: Theme(
                  data: readerTheme,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                        spacing: AppSpace.sm,
                        runSpacing: AppSpace.sm,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSpace.md,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: scheme.secondaryContainer,
                              borderRadius: BorderRadius.circular(100),
                            ),
                            child: Text(
                              article.topic,
                              style: theme.textTheme.labelMedium?.copyWith(
                                color: scheme.onSecondaryContainer,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.schedule_rounded,
                                size: 16,
                                color: scheme.onSurfaceVariant,
                              ),
                              const SizedBox(width: 5),
                              Text(
                                minutesLabel(article.minutes),
                                style: theme.textTheme.labelMedium,
                              ),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpace.lg),
                      Text(
                        article.title,
                        style: theme.textTheme.displayMedium?.copyWith(
                          height: 1.35,
                        ),
                      ),
                      const SizedBox(height: AppSpace.lg),
                      Row(
                        children: [
                          EmojiArtwork(emoji: article.emoji, size: 48),
                          const SizedBox(width: AppSpace.md),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  article.source,
                                  style: theme.textTheme.labelLarge,
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  relativeAge(article.ageMinutes),
                                  style: theme.textTheme.bodySmall,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpace.lg),
                      Divider(color: scheme.outlineVariant),
                      const SizedBox(height: AppSpace.lg),
                      Text(
                        article.summary,
                        style: theme.textTheme.bodyLarge?.copyWith(
                          fontWeight: FontWeight.w600,
                          height: 1.65,
                        ),
                      ),
                      const SizedBox(height: AppSpace.lg),
                      for (final paragraph in article.body)
                        Padding(
                          padding: const EdgeInsets.only(bottom: AppSpace.lg),
                          child: Text(
                            paragraph,
                            style: theme.textTheme.bodyLarge?.copyWith(
                              height: 1.85,
                            ),
                          ),
                        ),
                      const SizedBox(height: AppSpace.sm),
                      Row(
                        children: [
                          const Expanded(child: Divider()),
                          Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSpace.md,
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Container(
                                  width: 8,
                                  height: 8,
                                  decoration: BoxDecoration(
                                    color: scheme.secondary,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  'انتهى الموجز',
                                  style: theme.textTheme.labelMedium,
                                ),
                              ],
                            ),
                          ),
                          const Expanded(child: Divider()),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Container(
          decoration: BoxDecoration(
            color: scheme.surface,
            border: Border(
              top: BorderSide(
                color: scheme.outlineVariant.withValues(alpha: 0.7),
              ),
            ),
          ),
          padding: const EdgeInsets.fromLTRB(
            AppSpace.lg,
            AppSpace.md,
            AppSpace.lg,
            AppSpace.md,
          ),
          child: Row(
            children: [
              Expanded(
                child: FilledButton.icon(
                  onPressed: () {
                    HapticFeedback.mediumImpact();
                    state.toggleSaved(article.id);
                  },
                  style: saved
                      ? FilledButton.styleFrom(
                          backgroundColor: scheme.secondaryContainer,
                          foregroundColor: scheme.onSecondaryContainer,
                        )
                      : null,
                  icon: AnimatedSwitcher(
                    duration: reduceMotion
                        ? Duration.zero
                        : const Duration(milliseconds: 220),
                    transitionBuilder: (child, animation) =>
                        ScaleTransition(scale: animation, child: child),
                    child: Icon(
                      saved
                          ? Icons.bookmark_rounded
                          : Icons.bookmark_border_rounded,
                      key: ValueKey<bool>(saved),
                    ),
                  ),
                  label: Text(
                    saved ? 'محفوظ في مكتبتك' : 'احفظ للقراءة لاحقًا',
                  ),
                ),
              ),
              const SizedBox(width: AppSpace.md),
              IconButton.filledTonal(
                tooltip: 'حجم الخط',
                onPressed: () => _showTextSizeSheet(context),
                icon: const Icon(Icons.format_size_rounded),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showTextSizeSheet(BuildContext context) {
    const options = <({String label, double scale})>[
      (label: 'مضغوط', scale: 0.9),
      (label: 'مريح', scale: 1.0),
      (label: 'كبير', scale: 1.15),
      (label: 'كبير جدًا', scale: 1.35),
    ];

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) {
        final state = AppScope.of(sheetContext);
        final theme = Theme.of(sheetContext);
        final scheme = theme.colorScheme;
        final systemScale =
            MediaQuery.textScalerOf(sheetContext).scale(100) / 100;
        final previewScaler =
            TextScaler.linear(systemScale * state.readerScale);

        return SafeArea(
          top: false,
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(
              AppSpace.xl,
              0,
              AppSpace.xl,
              AppSpace.xl,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text('حجم الخط', style: theme.textTheme.titleLarge),
                const SizedBox(height: AppSpace.xs),
                Text(
                  'اختر الحجم الأكثر راحة لعينيك أثناء القراءة.',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: AppSpace.lg),
                Wrap(
                  spacing: AppSpace.sm,
                  runSpacing: AppSpace.sm,
                  children: [
                    for (final option in options)
                      ChoiceChip(
                        label: Text(option.label),
                        selected:
                            (state.readerScale - option.scale).abs() < 0.01,
                        onSelected: (_) {
                          HapticFeedback.selectionClick();
                          state.setReaderScale(option.scale);
                        },
                      ),
                  ],
                ),
                const SizedBox(height: AppSpace.lg),
                Container(
                  padding: const EdgeInsets.all(AppSpace.lg),
                  decoration: BoxDecoration(
                    color: scheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(AppRadius.lg),
                  ),
                  child: MediaQuery(
                    data: MediaQuery.of(sheetContext).copyWith(
                      textScaler: previewScaler,
                    ),
                    child: Text(
                      'هكذا سيبدو النص أثناء القراءة، بهدوء ووضوح.',
                      style: theme.textTheme.bodyLarge?.copyWith(height: 1.7),
                    ),
                  ),
                ),
                const SizedBox(height: AppSpace.xl),
                FilledButton(
                  onPressed: () => Navigator.of(sheetContext).pop(),
                  child: const Text('تم'),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _ReadingProgress extends StatelessWidget {
  const _ReadingProgress({required this.progress});

  final ValueListenable<double> progress;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return SizedBox(
      height: 4,
      child: ValueListenableBuilder<double>(
        valueListenable: progress,
        builder: (context, value, _) {
          return Stack(
            fit: StackFit.expand,
            children: [
              ColoredBox(color: scheme.surfaceContainerHighest),
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: FractionallySizedBox(
                  widthFactor: value.clamp(0.0, 1.0),
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [scheme.primary, scheme.secondary],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
