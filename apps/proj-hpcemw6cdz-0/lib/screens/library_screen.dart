import 'package:flutter/material.dart';

import '../core/app_strings.dart';
import '../core/app_theme.dart';
import '../core/book_category.dart';
import '../core/motion.dart';
import '../models/novel.dart';
import '../state/library_controller.dart';
import '../widgets/common.dart';
import '../widgets/novel_cards.dart';
import 'admin_screen.dart';
import 'novel_detail_screen.dart';

class LibraryScreen extends StatefulWidget {
  const LibraryScreen({
    super.key,
    required this.controller,
    required this.selectedCategory,
    required this.onCategoryChanged,
  });

  final LibraryController controller;
  final BookCategory? selectedCategory;
  final ValueChanged<BookCategory?> onCategoryChanged;

  @override
  State<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends State<LibraryScreen> {
  final TextEditingController _searchController = TextEditingController();
  NovelSort _sort = NovelSort.latest;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _clearFilters() {
    _searchController.clear();
    widget.onCategoryChanged(null);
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
    final theme = Theme.of(context);
    final palette = RiwaqPalette.of(context);
    final controller = widget.controller;
    final category = widget.selectedCategory;
    final query = _searchController.text.trim();
    final results = controller.queryPublished(
      categoryKey: category?.key,
      query: query,
      sort: _sort,
    );
    final hasPublished = controller.publishedCount > 0;
    final counts = controller.categoryCounts();
    final filtered = query.isNotEmpty || category != null;
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final horizontal = width < 500 ? 18.0 : (width < 900 ? 28.0 : 40.0);
        return RefreshIndicator(
          onRefresh: controller.refreshNovels,
          color: palette.gold,
          backgroundColor: theme.colorScheme.surfaceContainerHigh,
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
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    s.libraryTitle,
                                    style: theme.textTheme.headlineMedium
                                        ?.copyWith(
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    hasPublished
                                        ? s.resultCount(results.length)
                                        : s.bookCount(0),
                                    style: theme.textTheme.bodyMedium?.copyWith(
                                      color: theme.colorScheme.onSurfaceVariant,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 12),
                            _SortButton(
                              sort: _sort,
                              onSelected: (value) =>
                                  setState(() => _sort = value),
                            ),
                          ],
                        ),
                        const SizedBox(height: 18),
                        TextField(
                          controller: _searchController,
                          onChanged: (_) => setState(() {}),
                          textInputAction: TextInputAction.search,
                          style: theme.textTheme.bodyLarge,
                          decoration: InputDecoration(
                            hintText: s.searchHint,
                            prefixIcon: const Icon(Icons.search_rounded),
                            suffixIcon: query.isEmpty
                                ? null
                                : IconButton(
                                    tooltip: s.clearSearch,
                                    onPressed: () {
                                      _searchController.clear();
                                      setState(() {});
                                    },
                                    icon: const Icon(Icons.close_rounded),
                                  ),
                          ),
                        ),
                        if (hasPublished) ...[
                          const SizedBox(height: 14),
                          SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            clipBehavior: Clip.none,
                            child: Row(
                              children: [
                                _FilterChip(
                                  label: s.allCategories,
                                  count: controller.publishedCount,
                                  selected: category == null,
                                  onTap: () => widget.onCategoryChanged(null),
                                ),
                                for (final item in BookCategory.ordered)
                                  if (counts[item] != null) ...[
                                    const SizedBox(width: 8),
                                    _FilterChip(
                                      label: s.categoryLabel(item),
                                      count: counts[item] ?? 0,
                                      selected: category == item,
                                      onTap: () =>
                                          widget.onCategoryChanged(item),
                                    ),
                                  ],
                              ],
                            ),
                          ),
                        ],
                        const SizedBox(height: 22),
                        if (!hasPublished)
                          _LibraryMessagePanel(
                            icon: Icons.auto_stories_outlined,
                            title: s.libraryEmptyTitle,
                            body: s.libraryEmptyBody,
                            actionLabel: s.openAdminCta,
                            actionIcon: Icons.lock_open_rounded,
                            onAction: _openAdmin,
                          )
                        else if (results.isEmpty)
                          _LibraryMessagePanel(
                            icon: Icons.search_off_rounded,
                            title: s.noResultsTitle,
                            body: s.noResultsBody,
                            actionLabel: s.clearFilters,
                            actionIcon: Icons.filter_alt_off_rounded,
                            onAction: _clearFilters,
                          )
                        else ...[
                          if (filtered)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 16),
                              child: TextButton.icon(
                                onPressed: _clearFilters,
                                icon: Icon(Icons.filter_alt_off_rounded,
                                    size: 18, color: palette.gold),
                                label: Text(s.clearFilters),
                              ),
                            ),
                          NovelGrid(
                            novels: results,
                            controller: controller,
                            heroTagPrefix:
                                'library-${category?.key ?? 'all'}-${_sort.name}',
                            onOpen: _openNovel,
                            shrinkWrap: true,
                            padding: EdgeInsets.zero,
                          ),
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

class _SortButton extends StatelessWidget {
  const _SortButton({required this.sort, required this.onSelected});

  final NovelSort sort;
  final ValueChanged<NovelSort> onSelected;

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    final theme = Theme.of(context);
    final items = <(NovelSort, String)>[
      (NovelSort.latest, s.sortLatest),
      (NovelSort.mostRead, s.sortMostRead),
      (NovelSort.mostDownloaded, s.sortMostDownloaded),
    ];
    return PopupMenuButton<NovelSort>(
      tooltip: s.sortBy,
      initialValue: sort,
      onSelected: onSelected,
      position: PopupMenuPosition.under,
      color: theme.colorScheme.surfaceContainerHigh,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      itemBuilder: (context) => [
        for (final (value, label) in items)
          PopupMenuItem<NovelSort>(
            value: value,
            child: Row(
              children: [
                Icon(
                  value == sort ? Icons.check_rounded : Icons.sort_rounded,
                  size: 20,
                  color: value == sort
                      ? theme.colorScheme.primary
                      : theme.colorScheme.onSurfaceVariant,
                ),
                const SizedBox(width: 10),
                Text(label),
              ],
            ),
          ),
      ],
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
            Icon(Icons.swap_vert_rounded, color: theme.colorScheme.onSurface),
            const SizedBox(width: 6),
            Text(s.sortBy, style: theme.textTheme.labelLarge),
          ],
        ),
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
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
    return PressableScale(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      semanticLabel: '$label، $count',
      child: AnimatedContainer(
        duration: RiwaqMotion.quick,
        curve: RiwaqMotion.enter,
        constraints: const BoxConstraints(minHeight: 48),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? scheme.primary : scheme.surfaceContainerLow,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: selected ? scheme.primary : scheme.outlineVariant,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              style: theme.textTheme.labelLarge?.copyWith(
                color: selected ? scheme.onPrimary : scheme.onSurface,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
              decoration: BoxDecoration(
                color: selected
                    ? scheme.onPrimary.withValues(alpha: 0.18)
                    : scheme.surfaceContainerHigh,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                '$count',
                style: theme.textTheme.labelSmall?.copyWith(
                  color: selected ? scheme.onPrimary : scheme.onSurfaceVariant,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LibraryMessagePanel extends StatelessWidget {
  const _LibraryMessagePanel({
    required this.icon,
    required this.title,
    required this.body,
    required this.actionLabel,
    required this.actionIcon,
    required this.onAction,
  });

  final IconData icon;
  final String title;
  final String body;
  final String actionLabel;
  final IconData actionIcon;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 40),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(RiwaqRadius.xl),
        border: Border.all(color: theme.colorScheme.outlineVariant),
      ),
      child: Column(
        children: [
          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              color: theme.colorScheme.surfaceContainerHigh,
              shape: BoxShape.circle,
            ),
            child:
                Icon(icon, size: 32, color: theme.colorScheme.onSurfaceVariant),
          ),
          const SizedBox(height: 18),
          Text(
            title,
            textAlign: TextAlign.center,
            style: theme.textTheme.titleLarge,
          ),
          const SizedBox(height: 8),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 460),
            child: Text(
              body,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
                height: 1.55,
              ),
            ),
          ),
          const SizedBox(height: 20),
          FilledButton.icon(
            onPressed: onAction,
            icon: Icon(actionIcon),
            label: Text(actionLabel),
          ),
        ],
      ),
    );
  }
}
