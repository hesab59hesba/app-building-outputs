import 'package:flutter/material.dart';

import '../app.dart';
import '../theme/app_theme.dart';
import '../utils/arabic_numbers.dart';
import '../widgets/empty_state.dart';
import '../widgets/snippet_card.dart';

class SavedScreen extends StatelessWidget {
  const SavedScreen({super.key, required this.onExplore});

  final VoidCallback onExplore;

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final theme = Theme.of(context);
    final palette = context.palette;
    final saved = state.savedSnippets;

    return SafeArea(
      bottom: false,
      child: CustomScrollView(
        physics: const BouncingScrollPhysics(
          parent: AlwaysScrollableScrollPhysics(),
        ),
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 22, 20, 0),
            sliver: SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'مكتبتك الشخصية',
                              style: theme.textTheme.labelLarge?.copyWith(
                                color: palette.accent,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'محفوظاتي',
                              style: theme.textTheme.headlineMedium,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: palette.surfaceAlt,
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(color: palette.border),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.bookmark_rounded,
                              size: 14,
                              color: theme.colorScheme.primary,
                            ),
                            const SizedBox(width: 5),
                            Text(
                              countLabel(saved.length, 'محفوظة', 'محفوظات'),
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: palette.muted,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'أكوادك التي قررت العودة إليها، بعيدة عن ضجيج التصفح.',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: palette.muted,
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (saved.isEmpty)
            const SliverToBoxAdapter(child: SizedBox(height: 8)),
          if (saved.isEmpty)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.only(bottom: 140),
                child: EmptyState(
                  icon: Icons.bookmark_border_rounded,
                  title: 'محفوظاتك هادئة الآن',
                  message:
                      'اضغط على علامة الحفظ في أي كود ليصبح في متناول يدك لاحقًا.',
                  actionLabel: 'استكشف الأكواد',
                  actionIcon: Icons.explore_rounded,
                  onAction: onExplore,
                ),
              ),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 22, 20, 150),
              sliver: SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 16),
                      child: SnippetCard(snippet: saved[index]),
                    );
                  },
                  childCount: saved.length,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
