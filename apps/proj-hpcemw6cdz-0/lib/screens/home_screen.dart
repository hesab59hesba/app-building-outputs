import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/app_strings.dart';
import '../core/app_theme.dart';
import '../core/book_category.dart';
import '../core/motion.dart';
import '../models/novel.dart';
import '../state/library_controller.dart';
import '../widgets/arch_mark.dart';
import '../widgets/common.dart';
import '../widgets/novel_cards.dart';
import 'admin_screen.dart';
import 'novel_detail_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.controller,
    required this.onOpenCategory,
    required this.onOpenLibrary,
  });

  final LibraryController controller;
  final ValueChanged<BookCategory> onOpenCategory;
  final VoidCallback onOpenLibrary;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _clearSearch() {
    _searchController.clear();
    setState(() {});
  }

  void _openNovel(Novel novel, String heroTag) {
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

  void _openAdmin() {
    Navigator.of(context).push(
      RiwaqPageRoute<void>(
        builder: (_) => AdminScreen(controller: widget.controller),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    final controller = widget.controller;
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final horizontal = width < 500 ? 18.0 : (width < 900 ? 28.0 : 40.0);
        final query = _searchController.text.trim();
        final published = controller.publishedNovels;
        final searching = query.isNotEmpty;
        final results = searching
            ? controller.queryPublished(query: query)
            : const <Novel>[];
        return RefreshIndicator(
          onRefresh: controller.refreshNovels,
          color: RiwaqPalette.of(context).gold,
          backgroundColor: Theme.of(context).colorScheme.surfaceContainerHigh,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: EdgeInsets.zero,
            children: [
              Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1120),
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(
                      horizontal,
                      10,
                      horizontal,
                      36,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _HomeTopBar(controller: controller),
                        const SizedBox(height: 18),
                        _HomeHero(
                          searchController: _searchController,
                          onQueryChanged: (_) => setState(() {}),
                          onClear: _clearSearch,
                        ),
                        const SizedBox(height: 30),
                        if (published.isEmpty)
                          _EmptyLibraryPanel(onOpenAdmin: _openAdmin)
                        else if (searching) ...[
                          SectionHeader(
                            title: s.searchResultsTitle,
                            subtitle: s.resultCount(results.length),
                          ),
                          const SizedBox(height: 18),
                          if (results.isEmpty)
                            _ResultsEmpty(
                              title: s.noResultsTitle,
                              body: s.noResultsBody,
                              actionLabel: s.clearFilters,
                              onAction: _clearSearch,
                            )
                          else
                            NovelGrid(
                              novels: results,
                              controller: controller,
                              heroTagPrefix: 'home-search',
                              onOpen: _openNovel,
                              shrinkWrap: true,
                              padding: EdgeInsets.zero,
                            ),
                        ] else ...[
                          if (controller.categoryCounts().isNotEmpty) ...[
                            SectionHeader(title: s.categoriesTitle),
                            const SizedBox(height: 14),
                            _CategoryRail(
                                controller: controller,
                                onOpen: widget.onOpenCategory),
                            const SizedBox(height: 34),
                          ],
                          SectionHeader(
                            title: s.latestTitle,
                            subtitle: s.latestSubtitle,
                            actionLabel: s.seeAll,
                            onAction: widget.onOpenLibrary,
                          ),
                          const SizedBox(height: 16),
                          _Shelf(
                            novels: controller.latestPublished(),
                            controller: controller,
                            heroPrefix: 'home-latest',
                            onOpen: _openNovel,
                          ),
                          const SizedBox(height: 34),
                          SectionHeader(
                            title: s.mostDownloadedTitle,
                            subtitle: s.mostDownloadedSubtitle,
                          ),
                          const SizedBox(height: 8),
                          _RankedList(
                            novels: controller.mostDownloaded(),
                            controller: controller,
                            onOpen: _openNovel,
                          ),
                          const SizedBox(height: 34),
                          SectionHeader(
                            title: s.mostReadTitle,
                            subtitle: s.mostReadSubtitle,
                            actionLabel: s.seeAll,
                            onAction: widget.onOpenLibrary,
                          ),
                          const SizedBox(height: 16),
                          _Shelf(
                            novels: controller.mostRead(),
                            controller: controller,
                            heroPrefix: 'home-reads',
                            metaBuilder: (novel) =>
                                s.readsMeta(novel.readCount),
                            onOpen: _openNovel,
                          ),
                          const SizedBox(height: 42),
                          _HomeFooter(),
                        ],
                        if (published.isEmpty) ...[
                          const SizedBox(height: 28),
                          _HomeFooter(),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _HomeTopBar extends StatelessWidget {
  const _HomeTopBar({required this.controller});

  final LibraryController controller;

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    final theme = Theme.of(context);
    final palette = RiwaqPalette.of(context);
    final dark = theme.brightness == Brightness.dark;
    return Row(
      children: [
        ArchMark(
          size: 34,
          color: palette.gold,
          accent: palette.goldBright,
          semanticLabel: s.appName,
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                s.appName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                  height: 1.15,
                ),
              ),
              Text(
                s.appNameLatin,
                maxLines: 1,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: palette.gold,
                  letterSpacing: 2.2,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        PressableScale(
          onTap: controller.toggleLocale,
          borderRadius: BorderRadius.circular(14),
          semanticLabel: s.changeLanguageTooltip,
          child: Tooltip(
            message: s.changeLanguageTooltip,
            excludeFromSemantics: true,
            child: Container(
              height: 48,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                color: theme.colorScheme.surfaceContainerLow,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: theme.colorScheme.outlineVariant),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.translate_rounded,
                      size: 18, color: theme.colorScheme.onSurface),
                  const SizedBox(width: 6),
                  Text(
                    s.languageButtonLabel,
                    style: theme.textTheme.labelLarge?.copyWith(fontSize: 13),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(width: 8),
        IconButton(
          tooltip: dark ? s.switchToLightTooltip : s.switchToDarkTooltip,
          onPressed: controller.toggleTheme,
          icon:
              Icon(dark ? Icons.light_mode_outlined : Icons.dark_mode_outlined),
          style: IconButton.styleFrom(
            backgroundColor: theme.colorScheme.surfaceContainerLow,
            foregroundColor: theme.colorScheme.onSurface,
            side: BorderSide(color: theme.colorScheme.outlineVariant),
            minimumSize: const Size(48, 48),
          ),
        ),
      ],
    );
  }
}

class _HomeHero extends StatelessWidget {
  const _HomeHero({
    required this.searchController,
    required this.onQueryChanged,
    required this.onClear,
  });

  final TextEditingController searchController;
  final ValueChanged<String> onQueryChanged;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    final theme = Theme.of(context);
    final palette = RiwaqPalette.of(context);
    final width = MediaQuery.sizeOf(context).width;
    final compact = width < 600;
    final hasText = searchController.text.isNotEmpty;
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: palette.inkGradient,
        borderRadius: BorderRadius.circular(RiwaqRadius.xl),
        border: Border.all(color: palette.goldBright.withValues(alpha: 0.24)),
        boxShadow: [
          BoxShadow(
            color:
                palette.inkDeep.withValues(alpha: palette.isDark ? 0.36 : 0.2),
            blurRadius: 30,
            offset: const Offset(0, 14),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(RiwaqRadius.xl),
        child: Stack(
          children: [
            PositionedDirectional(
              end: -52,
              top: -42,
              child: ExcludeSemantics(
                child: ArchWatermark(
                  color: palette.goldBright.withValues(alpha: 0.1),
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(
                compact ? 20 : 32,
                compact ? 22 : 32,
                compact ? 20 : 32,
                compact ? 22 : 30,
              ),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 700),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 7),
                      decoration: BoxDecoration(
                        color: palette.goldBright.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(
                          color: palette.goldBright.withValues(alpha: 0.34),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 7,
                            height: 7,
                            decoration: BoxDecoration(
                              color: palette.goldBright,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Flexible(
                            child: Text(
                              s.heroKicker,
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
                      s.heroHeading,
                      style: (compact
                              ? theme.textTheme.displaySmall
                              : theme.textTheme.displayLarge)
                          ?.copyWith(
                        color: palette.onInk,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      s.heroBody,
                      style: theme.textTheme.bodyLarge?.copyWith(
                        color: palette.onInkMuted,
                        height: 1.55,
                      ),
                    ),
                    SizedBox(height: compact ? 20 : 24),
                    TextField(
                      controller: searchController,
                      onChanged: onQueryChanged,
                      textInputAction: TextInputAction.search,
                      style: theme.textTheme.bodyLarge?.copyWith(
                        color: palette.onField,
                      ),
                      cursorColor: palette.onField,
                      decoration: InputDecoration(
                        filled: true,
                        fillColor: palette.fieldFill,
                        hintText: s.searchHint,
                        hintStyle: theme.textTheme.bodyLarge?.copyWith(
                          color: palette.fieldHint,
                        ),
                        prefixIcon: Icon(
                          Icons.search_rounded,
                          color: palette.onField.withValues(alpha: 0.72),
                        ),
                        suffixIcon: hasText
                            ? IconButton(
                                tooltip: s.clearSearch,
                                onPressed: onClear,
                                icon: Icon(Icons.close_rounded,
                                    color: palette.onField),
                              )
                            : null,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 16,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: BorderSide.none,
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: BorderSide.none,
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide:
                              BorderSide(color: palette.goldBright, width: 1.8),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Wrap(
                      spacing: 16,
                      runSpacing: 8,
                      children: [
                        _TrustItem(
                            icon: Icons.person_off_outlined,
                            label: s.noAccountsLabel),
                        _TrustItem(
                            icon: Icons.chrome_reader_mode_outlined,
                            label: s.readInAppLabel),
                        _TrustItem(
                            icon: Icons.download_for_offline_outlined,
                            label: s.directDownloadLabel),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TrustItem extends StatelessWidget {
  const _TrustItem({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final palette = RiwaqPalette.of(context);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 16, color: palette.goldBright),
        const SizedBox(width: 6),
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: palette.onInkMuted,
              ),
        ),
      ],
    );
  }
}

class _EmptyLibraryPanel extends StatelessWidget {
  const _EmptyLibraryPanel({required this.onOpenAdmin});

  final VoidCallback onOpenAdmin;

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    final theme = Theme.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(RiwaqRadius.xl),
        border: Border.all(color: theme.colorScheme.outlineVariant),
      ),
      child: EmptyStateView(
        title: s.emptyLibraryTitle,
        body: s.emptyLibraryBody,
        actionLabel: s.emptyLibraryAdminCta,
        actionIcon: Icons.lock_open_rounded,
        onAction: onOpenAdmin,
      ),
    );
  }
}

class _ResultsEmpty extends StatelessWidget {
  const _ResultsEmpty({
    required this.title,
    required this.body,
    required this.actionLabel,
    required this.onAction,
  });

  final String title;
  final String body;
  final String actionLabel;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 36),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(RiwaqRadius.lg),
        border: Border.all(color: theme.colorScheme.outlineVariant),
      ),
      child: Column(
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: theme.colorScheme.surfaceContainerHigh,
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.search_off_rounded,
              size: 30,
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            title,
            textAlign: TextAlign.center,
            style: theme.textTheme.titleLarge,
          ),
          const SizedBox(height: 6),
          Text(
            body,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 18),
          OutlinedButton.icon(
            onPressed: onAction,
            icon: const Icon(Icons.filter_alt_off_rounded),
            label: Text(actionLabel),
          ),
        ],
      ),
    );
  }
}

class _CategoryRail extends StatelessWidget {
  const _CategoryRail({required this.controller, required this.onOpen});

  final LibraryController controller;
  final ValueChanged<BookCategory> onOpen;

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    final counts = controller.categoryCounts();
    final categories = BookCategory.ordered
        .where((category) => counts[category] != null)
        .toList(growable: false);
    final scale = MediaQuery.textScalerOf(context).scale(14) / 14;
    final railHeight = 68 + (scale.clamp(1.0, 1.6) - 1) * 38;
    return SizedBox(
      height: railHeight,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: categories.length,
        separatorBuilder: (context, index) => const SizedBox(width: 10),
        itemBuilder: (context, index) {
          final category = categories[index];
          final count = counts[category] ?? 0;
          return _CategoryTile(
            category: category,
            subtitle: s.bookCount(count),
            onTap: () {
              HapticFeedback.selectionClick();
              onOpen(category);
            },
          );
        },
      ),
    );
  }
}

class _CategoryTile extends StatelessWidget {
  const _CategoryTile({
    required this.category,
    required this.subtitle,
    required this.onTap,
  });

  final BookCategory category;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = RiwaqPalette.of(context);
    final s = AppStrings.of(context);
    return PressableScale(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      semanticLabel: '${s.categoryLabel(category)}، $subtitle',
      child: Container(
        padding: const EdgeInsetsDirectional.fromSTEB(10, 10, 16, 10),
        decoration: BoxDecoration(
          color: theme.colorScheme.surfaceContainerLow,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: theme.colorScheme.outlineVariant),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: palette.goldTint,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(category.icon, size: 21, color: palette.gold),
            ),
            const SizedBox(width: 10),
            Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  s.categoryLabel(category),
                  maxLines: 1,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  maxLines: 1,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Shelf extends StatelessWidget {
  const _Shelf({
    required this.novels,
    required this.controller,
    required this.heroPrefix,
    required this.onOpen,
    this.metaBuilder,
  });

  final List<Novel> novels;
  final LibraryController controller;
  final String heroPrefix;
  final void Function(Novel novel, String heroTag) onOpen;
  final String Function(Novel novel)? metaBuilder;

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    final width = MediaQuery.sizeOf(context).width;
    final cardWidth = width >= 1000 ? 160.0 : (width >= 600 ? 148.0 : 132.0);
    final scale = MediaQuery.textScalerOf(context).scale(14) / 14;
    final shelfHeight =
        cardWidth * 1.5 + 112 + (scale.clamp(1.0, 1.6) - 1) * 96;
    return SizedBox(
      height: shelfHeight,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: novels.length,
        separatorBuilder: (context, index) => const SizedBox(width: 16),
        itemBuilder: (context, index) {
          final novel = novels[index];
          final tag = '$heroPrefix-${novel.id}';
          return SizedBox(
            width: cardWidth,
            child: ShelfCard(
              novel: novel,
              coverPath: controller.coverPathFor(novel),
              metaText:
                  metaBuilder?.call(novel) ?? s.categoryLabel(novel.category),
              heroTag: tag,
              onTap: () => onOpen(novel, tag),
            ),
          );
        },
      ),
    );
  }
}

class _RankedList extends StatelessWidget {
  const _RankedList({
    required this.novels,
    required this.controller,
    required this.onOpen,
  });

  final List<Novel> novels;
  final LibraryController controller;
  final void Function(Novel novel, String heroTag) onOpen;

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    final theme = Theme.of(context);
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 880),
      child: Column(
        children: [
          for (var i = 0; i < novels.length; i++) ...[
            if (i > 0) Divider(color: theme.colorScheme.outlineVariant),
            Builder(
              builder: (context) {
                final novel = novels[i];
                final tag = 'home-downloads-${novel.id}-$i';
                return RankedBookRow(
                  rank: i + 1,
                  novel: novel,
                  coverPath: controller.coverPathFor(novel),
                  heroTag: tag,
                  metaText: s.downloadsMeta(novel.downloadCount),
                  onTap: () => onOpen(novel, tag),
                );
              },
            ),
          ],
        ],
      ),
    );
  }
}

class _HomeFooter extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    final theme = Theme.of(context);
    final palette = RiwaqPalette.of(context);
    return Center(
      child: Column(
        children: [
          ArchMark(size: 34, color: palette.gold, accent: palette.goldBright),
          const SizedBox(height: 10),
          Text(
            s.homeFooter,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            s.appNameLatin,
            style: theme.textTheme.labelSmall?.copyWith(
              color: palette.gold,
              letterSpacing: 2.4,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
