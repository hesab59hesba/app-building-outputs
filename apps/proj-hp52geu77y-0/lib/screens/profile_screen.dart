import 'package:flutter/material.dart';

import '../app.dart';
import '../theme/app_theme.dart';
import '../utils/arabic_numbers.dart';
import '../widgets/empty_state.dart';
import '../widgets/section_header.dart';
import '../widgets/settings_sheet.dart';
import '../widgets/snippet_card.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final palette = context.palette;
    final mine = state.mySnippets;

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
                              'ملفي',
                              style: theme.textTheme.labelLarge?.copyWith(
                                color: palette.accent,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'مساحتك بين الأكواد',
                              style: theme.textTheme.headlineMedium,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      IconButton(
                        tooltip: 'الإعدادات',
                        onPressed: () => showSettingsSheet(context),
                        icon: const Icon(Icons.tune_rounded),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      Stack(
                        clipBehavior: Clip.none,
                        children: [
                          Container(
                            width: 64,
                            height: 64,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: scheme.primary,
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color: scheme.primary.withValues(alpha: 0.24),
                                  blurRadius: 20,
                                  offset: const Offset(0, 8),
                                ),
                              ],
                            ),
                            child: Text(
                              'أ',
                              style: theme.textTheme.headlineSmall?.copyWith(
                                color: scheme.onPrimary,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          Positioned(
                            bottom: 2,
                            left: 2,
                            child: Container(
                              width: 18,
                              height: 18,
                              decoration: BoxDecoration(
                                color: scheme.secondary,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: palette.background,
                                  width: 3,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('أنت', style: theme.textTheme.titleLarge),
                            const SizedBox(height: 2),
                            Text(
                              '\u2066@you\u2069 · مطوّر يشارك ما يتعلمه',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: palette.muted,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 22),
                  IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(
                          child: _StatTile(
                            icon: Icons.code_rounded,
                            value: arabicNumber(mine.length),
                            label: 'مشاركات',
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _StatTile(
                            icon: Icons.bookmark_rounded,
                            value: arabicNumber(state.savedCount),
                            label: 'محفوظات',
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _StatTile(
                            icon: Icons.content_copy_rounded,
                            value: arabicNumber(state.copyCount),
                            label: 'مرات النسخ',
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 28),
                  SectionHeader(
                    title: 'مشاركاتي',
                    subtitle: 'كل ما نشرته من هذه المساحة.',
                    count: countLabel(mine.length, 'مشاركة', 'مشاركات'),
                  ),
                  const SizedBox(height: 14),
                ],
              ),
            ),
          ),
          if (mine.isEmpty)
            const SliverToBoxAdapter(
              child: EmptyState(
                icon: Icons.edit_note_rounded,
                title: 'لم تنشر كودًا بعد',
                message:
                    'ابدأ بمقتطف صغير وشاركه مع من يبني مثلك، من زر شارك كودًا بالأسفل.',
              ),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
              sliver: SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 16),
                      child: SnippetCard(snippet: mine[index]),
                    );
                  },
                  childCount: mine.length,
                ),
              ),
            ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 150),
            sliver: SliverToBoxAdapter(
              child: Material(
                color: palette.surfaceAlt,
                clipBehavior: Clip.antiAlias,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                  side: BorderSide(color: palette.border),
                ),
                child: ListTile(
                  onTap: () => showSettingsSheet(context),
                  leading: Icon(
                    Icons.palette_outlined,
                    color: scheme.onSurfaceVariant,
                  ),
                  title: Text(
                    'المظهر والحركة',
                    style: theme.textTheme.titleMedium,
                  ),
                  subtitle: Text(
                    'فاتح أو داكن، وتقليل الحركة.',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: palette.muted,
                    ),
                  ),
                  trailing: Icon(
                    Icons.chevron_left_rounded,
                    color: palette.muted,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({
    required this.icon,
    required this.value,
    required this.label,
  });

  final IconData icon;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final palette = context.palette;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
      decoration: BoxDecoration(
        color: scheme.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: palette.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: palette.accentSoft,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, size: 17, color: palette.accent),
          ),
          const SizedBox(height: 10),
          Text(
            value,
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w800,
              height: 1.1,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: theme.textTheme.labelSmall?.copyWith(color: palette.muted),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}
