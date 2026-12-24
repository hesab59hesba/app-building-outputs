import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/app_strings.dart';
import '../core/app_theme.dart';
import '../core/motion.dart';
import '../models/novel.dart';
import '../state/library_controller.dart';
import '../widgets/book_cover.dart';
import '../widgets/common.dart';
import '../widgets/novel_cards.dart';
import 'reader_screen.dart';

enum _DetailBusy { none, read, download }

class NovelDetailScreen extends StatefulWidget {
  const NovelDetailScreen({
    super.key,
    required this.controller,
    required this.novel,
    this.heroTag,
  });

  final LibraryController controller;
  final Novel novel;
  final String? heroTag;

  @override
  State<NovelDetailScreen> createState() => _NovelDetailScreenState();
}

class _NovelDetailScreenState extends State<NovelDetailScreen> {
  _DetailBusy _busy = _DetailBusy.none;

  Future<void> _openReader(Novel novel) async {
    if (_busy != _DetailBusy.none) return;
    setState(() => _busy = _DetailBusy.read);
    try {
      await widget.controller.recordRead(novel);
    } catch (_) {
      // Opening the book must not be blocked by a failed counter update.
    }
    if (!mounted) return;
    setState(() => _busy = _DetailBusy.none);
    HapticFeedback.lightImpact();
    final pdfPath = widget.controller.pdfPathFor(novel);
    await Navigator.of(context).push(
      RiwaqPageRoute<void>(
        builder: (_) => ReaderScreen(novel: novel, pdfPath: pdfPath),
      ),
    );
  }

  Future<void> _download(Novel novel) async {
    if (_busy != _DetailBusy.none) return;
    final s = AppStrings.of(context);
    setState(() => _busy = _DetailBusy.download);
    try {
      await widget.controller.downloadNovel(novel);
      if (!mounted) return;
      HapticFeedback.lightImpact();
      showRiwaqSnack(
        context,
        message: s.downloadSavedTitle,
        description: s.downloadSavedBody,
        icon: Icons.download_done_rounded,
      );
    } catch (error) {
      if (!mounted) return;
      showRiwaqSnack(
        context,
        message: s.downloadFailedTitle,
        description: s.describeLibraryError(error),
        icon: Icons.error_outline_rounded,
        isError: true,
      );
    } finally {
      if (mounted) setState(() => _busy = _DetailBusy.none);
    }
  }

  void _openSimilar(Novel novel, String heroTag) {
    Navigator.of(context).push(
      RiwaqPageRoute<void>(
        builder: (_) => NovelDetailScreen(
          controller: widget.controller,
          novel: novel,
          heroTag: heroTag,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    return AnimatedBuilder(
      animation: widget.controller,
      builder: (context, _) {
        final controller = widget.controller;
        final live = controller.novelById(widget.novel.id) ?? widget.novel;
        final similar = controller.similarTo(live);
        final palette = RiwaqPalette.of(context);
        final theme = Theme.of(context);
        return Scaffold(
          body: CustomScrollView(
            slivers: [
              SliverAppBar(
                pinned: true,
                backgroundColor: palette.ink,
                foregroundColor: palette.onInk,
                surfaceTintColor: Colors.transparent,
                elevation: 0,
                scrolledUnderElevation: 0,
                systemOverlayStyle: SystemUiOverlayStyle.light,
                leading: BackButton(
                  color: palette.onInk,
                  onPressed: () => Navigator.of(context).maybePop(),
                ),
                title: Text(
                  live.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: palette.onInk,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: _DetailHero(
                  novel: live,
                  coverPath: controller.coverPathFor(live),
                  heroTag: widget.heroTag,
                ),
              ),
              SliverToBoxAdapter(
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 1080),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 28, 20, 40),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 760),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _SectionTitle(title: s.detailAbout),
                                const SizedBox(height: 14),
                                Text(
                                  live.description,
                                  style: theme.textTheme.bodyLarge?.copyWith(
                                    height: 1.65,
                                    color: theme.colorScheme.onSurface,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          if (similar.isNotEmpty) ...[
                            const SizedBox(height: 36),
                            SectionHeader(
                              title: s.detailSimilar,
                              subtitle: s.categoryLabel(live.category),
                            ),
                            const SizedBox(height: 18),
                            _SimilarShelf(
                              novels: similar,
                              controller: controller,
                              parentId: live.id,
                              onOpen: _openSimilar,
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          bottomNavigationBar: _DetailActionBar(
            busy: _busy,
            onRead: () => _openReader(live),
            onDownload: () => _download(live),
          ),
        );
      },
    );
  }
}

class _DetailHero extends StatelessWidget {
  const _DetailHero({
    required this.novel,
    required this.coverPath,
    required this.heroTag,
  });

  final Novel novel;
  final String? coverPath;
  final String? heroTag;

  @override
  Widget build(BuildContext context) {
    final palette = RiwaqPalette.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(gradient: palette.inkGradient),
      child: Stack(
        children: [
          PositionedDirectional(
            end: -70,
            top: -50,
            child: ExcludeSemantics(
              child: ArchWatermark(
                  color: palette.goldBright.withValues(alpha: 0.08)),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 36),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1040),
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final wide = constraints.maxWidth >= 720;
                    final coverWidth = wide
                        ? 228.0
                        : math.min(210.0, constraints.maxWidth * 0.58);
                    Widget cover = BookCover(
                      title: novel.title,
                      author: novel.author,
                      category: novel.category,
                      coverPath: coverPath,
                      borderRadius: 20,
                    );
                    if (heroTag != null) {
                      cover = Hero(tag: heroTag!, child: cover);
                    }
                    final coverWidget = SizedBox(
                      width: coverWidth,
                      child: AspectRatio(
                        aspectRatio: 2 / 3,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(20),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.45),
                                blurRadius: 28,
                                offset: const Offset(0, 16),
                              ),
                            ],
                          ),
                          child: cover,
                        ),
                      ),
                    );
                    final info = _HeroInfo(novel: novel, centered: !wide);
                    if (wide) {
                      return Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          coverWidget,
                          const SizedBox(width: 36),
                          Expanded(child: info),
                        ],
                      );
                    }
                    return Column(
                      children: [
                        coverWidget,
                        const SizedBox(height: 24),
                        info,
                      ],
                    );
                  },
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class ArchWatermark extends StatelessWidget {
  const ArchWatermark({super.key, required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 260,
      height: 300,
      child: CustomPaint(painter: _ArchWatermarkPainter(color: color)),
    );
  }
}

class _ArchWatermarkPainter extends CustomPainter {
  const _ArchWatermarkPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 20
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final arch = Path()
      ..moveTo(w * 0.12, h * 0.97)
      ..lineTo(w * 0.12, h * 0.58)
      ..cubicTo(w * 0.12, h * 0.28, w * 0.28, h * 0.08, w * 0.5, h * 0.02)
      ..cubicTo(w * 0.72, h * 0.08, w * 0.88, h * 0.28, w * 0.88, h * 0.58)
      ..lineTo(w * 0.88, h * 0.97);
    canvas.drawPath(arch, paint);
    canvas.drawLine(
      Offset(w * 0.24, h * 0.97),
      Offset(w * 0.24, h * 0.6),
      paint..strokeWidth = 8,
    );
    canvas.drawLine(
      Offset(w * 0.76, h * 0.97),
      Offset(w * 0.76, h * 0.6),
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant _ArchWatermarkPainter oldDelegate) =>
      oldDelegate.color != color;
}

class _HeroInfo extends StatelessWidget {
  const _HeroInfo({required this.novel, required this.centered});

  final Novel novel;
  final bool centered;

  @override
  Widget build(BuildContext context) {
    final palette = RiwaqPalette.of(context);
    final theme = Theme.of(context);
    final s = AppStrings.of(context);
    final align = centered ? TextAlign.center : TextAlign.start;
    final cross =
        centered ? CrossAxisAlignment.center : CrossAxisAlignment.start;
    final wrapAlign = centered ? WrapAlignment.center : WrapAlignment.start;
    return Column(
      crossAxisAlignment: cross,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
          decoration: BoxDecoration(
            color: palette.goldBright.withValues(alpha: 0.14),
            borderRadius: BorderRadius.circular(999),
            border: Border.all(
              color: palette.goldBright.withValues(alpha: 0.38),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(novel.category.icon, size: 16, color: palette.goldBright),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  s.categoryLabel(novel.category),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: palette.goldBright,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Text(
          novel.title,
          textAlign: align,
          style: (centered
                  ? theme.textTheme.displaySmall
                  : theme.textTheme.displayMedium)
              ?.copyWith(color: palette.onInk, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 10),
        Text.rich(
          TextSpan(
            children: [
              TextSpan(
                text: '${s.byAuthorPrefix} ',
                style: TextStyle(
                  color: palette.onInkMuted,
                  fontWeight: FontWeight.w400,
                ),
              ),
              TextSpan(
                text: novel.author,
                style: TextStyle(
                  color: palette.onInk,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          textAlign: align,
          style: theme.textTheme.titleMedium,
        ),
        const SizedBox(height: 20),
        Wrap(
          alignment: wrapAlign,
          spacing: 18,
          runSpacing: 10,
          children: [
            if (novel.pages != null)
              _HeroStat(
                icon: Icons.menu_book_outlined,
                value: '${novel.pages}',
                label: s.pagesLabelShort,
              ),
            _HeroStat(
              icon: Icons.visibility_outlined,
              value: s.compactNumber(novel.readCount),
              label: s.readsLabel,
            ),
            _HeroStat(
              icon: Icons.download_rounded,
              value: s.compactNumber(novel.downloadCount),
              label: s.downloadsLabel,
            ),
          ],
        ),
      ],
    );
  }
}

class _HeroStat extends StatelessWidget {
  const _HeroStat({
    required this.icon,
    required this.value,
    required this.label,
  });

  final IconData icon;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final palette = RiwaqPalette.of(context);
    final theme = Theme.of(context);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 17, color: palette.goldBright),
        const SizedBox(width: 6),
        Text(
          value,
          style: theme.textTheme.labelLarge?.copyWith(
            color: palette.onInk,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(width: 4),
        Text(
          label,
          style: theme.textTheme.bodySmall?.copyWith(color: palette.onInkMuted),
        ),
      ],
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    final palette = RiwaqPalette.of(context);
    return Row(
      children: [
        Container(
          width: 4,
          height: 20,
          decoration: BoxDecoration(
            color: palette.gold,
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(title, style: Theme.of(context).textTheme.headlineSmall),
        ),
      ],
    );
  }
}

class _SimilarShelf extends StatelessWidget {
  const _SimilarShelf({
    required this.novels,
    required this.controller,
    required this.parentId,
    required this.onOpen,
  });

  final List<Novel> novels;
  final LibraryController controller;
  final int parentId;
  final void Function(Novel novel, String heroTag) onOpen;

  @override
  Widget build(BuildContext context) {
    final layout = MediaQuery.sizeOf(context).width;
    final cardWidth = layout >= 700 ? 156.0 : 140.0;
    final scale = MediaQuery.textScalerOf(context).scale(14) / 14;
    final shelfHeight =
        cardWidth * 1.5 + 104 + (scale.clamp(1.0, 1.6) - 1) * 92;
    final s = AppStrings.of(context);
    return SizedBox(
      height: shelfHeight,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: novels.length,
        separatorBuilder: (context, index) => const SizedBox(width: 16),
        itemBuilder: (context, index) {
          final novel = novels[index];
          final tag = 'similar-$parentId-${novel.id}';
          return SizedBox(
            width: cardWidth,
            child: ShelfCard(
              novel: novel,
              coverPath: controller.coverPathFor(novel),
              metaText: s.categoryLabel(novel.category),
              heroTag: tag,
              onTap: () => onOpen(novel, tag),
            ),
          );
        },
      ),
    );
  }
}

class _DetailActionBar extends StatelessWidget {
  const _DetailActionBar({
    required this.busy,
    required this.onRead,
    required this.onDownload,
  });

  final _DetailBusy busy;
  final VoidCallback onRead;
  final VoidCallback onDownload;

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    final palette = RiwaqPalette.of(context);
    final theme = Theme.of(context);
    final isBusy = busy != _DetailBusy.none;
    final reading = busy == _DetailBusy.read;
    final downloading = busy == _DetailBusy.download;

    final readButton = FilledButton.icon(
      onPressed: isBusy ? null : onRead,
      icon: reading
          ? const SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(strokeWidth: 2.2),
            )
          : const Icon(Icons.menu_book_rounded),
      label: Text(s.readNow),
    );
    final downloadButton = OutlinedButton.icon(
      onPressed: isBusy ? null : onDownload,
      style: OutlinedButton.styleFrom(
        foregroundColor: palette.gold,
        side:
            BorderSide(color: palette.gold.withValues(alpha: 0.55), width: 1.3),
      ),
      icon: downloading
          ? SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(
                strokeWidth: 2.2,
                color: palette.gold,
              ),
            )
          : const Icon(Icons.download_rounded),
      label: Text(downloading ? s.downloading : s.downloadPdf),
    );

    return DecoratedBox(
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerLow,
        border: Border(
          top: BorderSide(color: theme.colorScheme.outlineVariant),
        ),
        boxShadow: [
          BoxShadow(
            color:
                palette.shadow.withValues(alpha: palette.isDark ? 0.3 : 0.08),
            blurRadius: 20,
            offset: const Offset(0, -6),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
          child: Center(
            heightFactor: 1,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 760),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final textScale =
                      MediaQuery.textScalerOf(context).scale(14) / 14;
                  final stack = constraints.maxWidth < 380 || textScale > 1.25;
                  if (stack) {
                    return Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        readButton,
                        const SizedBox(height: 8),
                        downloadButton,
                      ],
                    );
                  }
                  return Row(
                    children: [
                      Expanded(child: readButton),
                      const SizedBox(width: 12),
                      Expanded(child: downloadButton),
                    ],
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}
