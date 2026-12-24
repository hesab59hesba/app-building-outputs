import 'package:flutter/material.dart';

import '../core/app_strings.dart';
import '../core/app_theme.dart';
import '../models/novel.dart';
import '../state/library_controller.dart';
import 'book_cover.dart';
import 'common.dart';

class ShelfCard extends StatelessWidget {
  const ShelfCard({
    super.key,
    required this.novel,
    required this.coverPath,
    required this.metaText,
    required this.onTap,
    this.heroTag,
  });

  final Novel novel;
  final String? coverPath;
  final String metaText;
  final VoidCallback onTap;
  final String? heroTag;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = RiwaqPalette.of(context);
    Widget cover = BookCover(
      title: novel.title,
      author: novel.author,
      category: novel.category,
      coverPath: coverPath,
    );
    if (heroTag != null) {
      cover = Hero(tag: heroTag!, child: cover);
    }
    return PressableScale(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      semanticLabel: '${novel.title}، ${novel.author}',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AspectRatio(
            aspectRatio: 2 / 3,
            child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(14),
                boxShadow: [
                  BoxShadow(
                    color: palette.inkDeep.withValues(
                      alpha: palette.isDark ? 0.42 : 0.2,
                    ),
                    blurRadius: 16,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: cover,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            novel.title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
              height: 1.3,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            novel.author,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
              fontSize: 12.5,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            metaText,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.labelSmall?.copyWith(
              color: palette.gold,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class RankedBookRow extends StatelessWidget {
  const RankedBookRow({
    super.key,
    required this.rank,
    required this.novel,
    required this.coverPath,
    required this.onTap,
    this.heroTag,
    this.metaText,
  });

  final int rank;
  final Novel novel;
  final String? coverPath;
  final VoidCallback onTap;
  final String? heroTag;
  final String? metaText;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = RiwaqPalette.of(context);
    final rankLabel = rank.toString().padLeft(2, '0');
    Widget cover = BookCover(
      title: novel.title,
      author: novel.author,
      category: novel.category,
      coverPath: coverPath,
      borderRadius: 8,
    );
    if (heroTag != null) {
      cover = Hero(tag: heroTag!, child: cover);
    }
    final forward = Directionality.of(context) == TextDirection.rtl
        ? Icons.chevron_left_rounded
        : Icons.chevron_right_rounded;
    return PressableScale(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      semanticLabel: '${novel.title}، ${novel.author}',
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Row(
          children: [
            SizedBox(
              width: 42,
              child: Text(
                rankLabel,
                style: theme.textTheme.headlineSmall?.copyWith(
                  color: palette.gold,
                  fontWeight: FontWeight.w700,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ),
            SizedBox(
              width: 54,
              height: 81,
              child: cover,
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    novel.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    novel.author,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  if (metaText != null) ...[
                    const SizedBox(height: 6),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.download_rounded,
                          size: 15,
                          color: palette.gold,
                        ),
                        const SizedBox(width: 4),
                        Flexible(
                          child: Text(
                            metaText!,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.labelMedium?.copyWith(
                              color: palette.gold,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: 8),
            Icon(forward, color: theme.colorScheme.onSurfaceVariant, size: 22),
          ],
        ),
      ),
    );
  }
}

class NovelGrid extends StatelessWidget {
  const NovelGrid({
    super.key,
    required this.novels,
    required this.controller,
    required this.onOpen,
    this.heroTagPrefix = 'grid',
    this.shrinkWrap = false,
    this.physics,
    this.padding = EdgeInsets.zero,
  });

  final List<Novel> novels;
  final LibraryController controller;
  final void Function(Novel novel, String heroTag) onOpen;
  final String heroTagPrefix;
  final bool shrinkWrap;
  final ScrollPhysics? physics;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    final scale = MediaQuery.textScalerOf(context).scale(14) / 14;
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final columns = width < 500
            ? 2
            : width < 760
                ? 3
                : width < 1020
                    ? 4
                    : 5;
        const spacing = 16.0;
        final itemWidth =
            (width - spacing * (columns - 1) - padding.horizontal) / columns;
        final itemHeight =
            itemWidth * 1.5 + 112 + (scale.clamp(1.0, 1.6) - 1) * 96;
        return GridView.builder(
          padding: padding,
          shrinkWrap: shrinkWrap,
          physics: physics ??
              (shrinkWrap ? const NeverScrollableScrollPhysics() : null),
          itemCount: novels.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: columns,
            crossAxisSpacing: spacing,
            mainAxisSpacing: 24,
            mainAxisExtent: itemHeight,
          ),
          itemBuilder: (context, index) {
            final novel = novels[index];
            final tag = '$heroTagPrefix-${novel.id}';
            return ShelfCard(
              novel: novel,
              coverPath: controller.coverPathFor(novel),
              metaText: AppStrings.of(context).categoryLabel(novel.category),
              heroTag: tag,
              onTap: () => onOpen(novel, tag),
            );
          },
        );
      },
    );
  }
}
