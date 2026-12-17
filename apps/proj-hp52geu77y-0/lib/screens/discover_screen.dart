import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../app.dart';
import '../models/snippet.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../utils/arabic_numbers.dart';
import '../widgets/brand_mark.dart';
import '../widgets/empty_state.dart';
import '../widgets/featured_card.dart';
import '../widgets/section_header.dart';
import '../widgets/settings_sheet.dart';
import '../widgets/snippet_card.dart';

class DiscoverScreen extends StatefulWidget {
  const DiscoverScreen({super.key});

  @override
  State<DiscoverScreen> createState() => _DiscoverScreenState();
}

class _DiscoverScreenState extends State<DiscoverScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final query = AppScope.of(context).query;
    if (_searchController.text != query) {
      _searchController.value = TextEditingValue(
        text: query,
        selection: TextSelection.collapsed(offset: query.length),
      );
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _clearFilters(AppState state) {
    _searchController.clear();
    state.clearFilters();
    FocusScope.of(context).unfocus();
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final palette = context.palette;
    final featured = state.featured;
    final feed = state.feedSnippets;
    final isFiltering = state.query.trim().isNotEmpty || state.language != null;

    return SafeArea(
      bottom: false,
      child: RefreshIndicator(
        onRefresh: state.refresh,
        color: scheme.primary,
        backgroundColor: scheme.surface,
        displacement: 28,
        edgeOffset: 8,
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(
            parent: BouncingScrollPhysics(),
          ),
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
              sliver: SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        const BrandMark(),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'أكواد ومشاركات',
                                style: theme.textTheme.titleMedium,
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'شارك، احفظ، انسخ.',
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: palette.muted,
                                ),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          tooltip: 'الإعدادات',
                          onPressed: () => showSettingsSheet(context),
                          icon: const Icon(Icons.tune_rounded),
                        ),
                      ],
                    ),
                    if (!isFiltering) ...[
                      const SizedBox(height: 26),
                      Text.rich(
                        TextSpan(
                          children: [
                            const TextSpan(text: 'كود اليوم،\n'),
                            TextSpan(
                              text: 'جاهز للنسخ.',
                              style: TextStyle(color: palette.accent),
                            ),
                          ],
                        ),
                        style: theme.textTheme.displaySmall,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'مقتطفات عملية من مطوّرين مثلك. انسخ ما تحتاجه، واحفظ ما ستعود إليه.',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: palette.muted,
                        ),
                      ),
                    ],
                    SizedBox(height: isFiltering ? 18 : 22),
                    TextField(
                      controller: _searchController,
                      onChanged: state.setQuery,
                      textInputAction: TextInputAction.search,
                      onTapOutside: (_) => FocusScope.of(context).unfocus(),
                      decoration: InputDecoration(
                        hintText: 'ابحث في الأكواد أو الأفكار',
                        prefixIcon: const Icon(Icons.search_rounded),
                        suffixIcon: state.query.isEmpty
                            ? null
                            : IconButton(
                                tooltip: 'مسح البحث',
                                onPressed: () => _clearFilters(state),
                                icon: const Icon(Icons.close_rounded),
                              ),
                      ),
                    ),
                    const SizedBox(height: 14),
                  ],
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: SizedBox(
                height: 54,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  itemCount: CodeLanguage.values.length + 1,
                  separatorBuilder: (_, __) => const SizedBox(width: 8),
                  itemBuilder: (context, index) {
                    final language =
                        index == 0 ? null : CodeLanguage.values[index - 1];
                    final selected = state.language == language;
                    return Center(
                      child: ChoiceChip(
                        label: Text(language?.label ?? 'الكل'),
                        selected: selected,
                        onSelected: (_) {
                          HapticFeedback.selectionClick();
                          state.setLanguage(language);
                        },
                        selectedColor: scheme.primary,
                        backgroundColor: scheme.surface,
                        labelStyle: theme.textTheme.labelLarge?.copyWith(
                          color: selected ? scheme.onPrimary : scheme.onSurface,
                        ),
                        side: BorderSide(
                          color: selected ? Colors.transparent : palette.border,
                        ),
                        showCheckmark: true,
                        checkmarkColor: scheme.onPrimary,
                      ),
                    );
                  },
                ),
              ),
            ),
            if (featured != null)
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
                sliver: SliverToBoxAdapter(
                  child: FeaturedCard(snippet: featured),
                ),
              ),
            SliverPadding(
              padding: EdgeInsets.fromLTRB(
                20,
                isFiltering ? 14 : 24,
                20,
                isFiltering ? 8 : 14,
              ),
              sliver: SliverToBoxAdapter(
                child: SectionHeader(
                  title: isFiltering ? 'نتائج البحث' : 'أحدث المشاركات',
                  subtitle: isFiltering
                      ? null
                      : 'اختيارات قصيرة تستحق أن تبقى قريبة.',
                  count: countLabel(feed.length, 'مشاركة', 'مشاركات'),
                ),
              ),
            ),
            if (feed.isEmpty)
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 140),
                  child: EmptyState(
                    icon: isFiltering
                        ? Icons.search_off_rounded
                        : Icons.code_off_rounded,
                    title: isFiltering ? 'لا نتائج مطابقة' : 'لا مشاركات بعد',
                    message: isFiltering
                        ? 'جرّب كلمة أقصر، أو أزل عامل التصفية.'
                        : 'كن أول من يشارك كودًا مع المجتمع.',
                    actionLabel: isFiltering ? 'مسح البحث والتصفية' : null,
                    actionIcon: Icons.filter_alt_off_rounded,
                    onAction: isFiltering ? () => _clearFilters(state) : null,
                  ),
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 150),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 16),
                        child: SnippetCard(snippet: feed[index]),
                      );
                    },
                    childCount: feed.length,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
