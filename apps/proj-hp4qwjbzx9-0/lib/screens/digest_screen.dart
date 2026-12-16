import 'package:flutter/material.dart';

import '../models/article.dart';
import '../state/app_scope.dart';
import '../theme/app_theme.dart';
import '../utils/arabic_format.dart';
import '../widgets/article_card.dart';
import '../widgets/states.dart';
import '../widgets/topic_chips.dart';
import 'article_screen.dart';

class DigestScreen extends StatelessWidget {
  const DigestScreen({super.key, required this.onOpenSettings});

  final VoidCallback onOpenSettings;

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    if (state.loading) {
      return const SafeArea(bottom: false, child: DigestSkeleton());
    }

    final now = DateTime.now();
    final compactHeader = state.digest.isEmpty && state.error == null;
    final header = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.fromLTRB(
            AppSpace.xl,
            AppSpace.xl,
            AppSpace.md,
            compactHeader ? AppSpace.md : AppSpace.xl,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Semantics(
                    header: true,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          'موجز',
                          style: Theme.of(context).textTheme.displayLarge,
                        ),
                        const SizedBox(width: 6),
                        Padding(
                          padding: const EdgeInsets.only(bottom: 9),
                          child: Container(
                            width: 10,
                            height: 10,
                            decoration: const BoxDecoration(
                              color: AppPalette.saffron,
                              shape: BoxShape.circle,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Spacer(),
                  if (state.refreshing)
                    const Padding(
                      padding: EdgeInsets.all(AppSpace.md),
                      child: SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(strokeWidth: 2.4),
                      ),
                    )
                  else
                    IconButton(
                      tooltip: 'حدّث موجزك',
                      onPressed: state.refresh,
                      icon: const Icon(Icons.refresh_rounded),
                    ),
                ],
              ),
              if (!compactHeader) ...[
                const SizedBox(height: AppSpace.sm),
                Text(
                  '${greetingFor(now)}، هذا موجزك اليوم',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: AppSpace.xs),
                Text(
                  arabicDate(now),
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ],
          ),
        ),
        if (!compactHeader) ...[
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpace.xl),
            child: Text(
              'أقسام موجزك',
              style: Theme.of(context).textTheme.titleSmall,
            ),
          ),
          const SizedBox(height: AppSpace.sm),
        ],
        TopicChips(
          selectedTopics: state.selectedTopics,
          allSelected: state.allTopicsSelected,
          onToggle: state.toggleTopic,
          onSelectAll: state.selectAllTopics,
        ),
        SizedBox(height: compactHeader ? AppSpace.md : AppSpace.xl),
      ],
    );

    Widget body;
    if (state.error != null) {
      body = SliverFillRemaining(
        hasScrollBody: false,
        child: ErrorState(
          title: 'تعذر تحديث موجزك',
          message:
              'لم نتمكن من جلب الأخبار الآن. تحقق من اتصالك ثم أعد المحاولة.',
          actionLabel: 'إعادة المحاولة',
          onRetry: state.refresh,
        ),
      );
    } else if (state.digest.isEmpty) {
      body = SliverFillRemaining(
        hasScrollBody: false,
        child: EmptyState(
          icon: Icons.tune_rounded,
          title: 'اختر أقسامك المفضلة',
          message: 'اختر قسمًا واحدًا على الأقل من الأعلى وسنجهّز موجزك.',
          actionLabel: 'افتح الإعدادات',
          onAction: onOpenSettings,
        ),
      );
    } else {
      final hero = state.heroArticle!;
      final rest = state.digestRest;
      final total = state.digest.length;
      body = SliverPadding(
        padding: const EdgeInsets.fromLTRB(
          AppSpace.xl,
          0,
          AppSpace.xl,
          AppSpace.xxl,
        ),
        sliver: SliverToBoxAdapter(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _HeroCard(
                  article: hero, onTap: () => _openArticle(context, hero)),
              const SizedBox(height: AppSpace.xl),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'موجزك اليوم',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                  ),
                  Text(
                    countLabel(total, 'قصة واحدة', 'قصتان', 'قصص'),
                    style: Theme.of(context).textTheme.labelMedium,
                  ),
                ],
              ),
              const SizedBox(height: AppSpace.md),
              if (rest.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: AppSpace.lg),
                  child: Text(
                    'هذه القصة هي كل ما اخترته اليوم. وسّع أقسامك لمزيد من الأخبار.',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                  ),
                )
              else
                ArticleList(
                  articles: rest,
                  onOpen: (article) => _openArticle(context, article),
                ),
            ],
          ),
        ),
      );
    }

    return SafeArea(
      bottom: false,
      child: RefreshIndicator(
        onRefresh: state.refresh,
        color: Theme.of(context).colorScheme.primary,
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            SliverToBoxAdapter(child: header),
            body,
          ],
        ),
      ),
    );
  }

  void _openArticle(BuildContext context, Article article) {
    AppScope.read(context).markRead(article.id);
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ArticleScreen(articleId: article.id),
      ),
    );
  }
}

class _HeroCard extends StatelessWidget {
  const _HeroCard({required this.article, required this.onTap});

  final Article article;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    const cream = AppPalette.cream;
    const paper = Color(0xFFF7E2C8);
    const paperInk = Color(0xFF4A2A08);

    return Material(
      type: MaterialType.transparency,
      child: Ink(
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: AlignmentDirectional.topStart,
            end: AlignmentDirectional.bottomEnd,
            colors: [Color(0xFF0F3D35), Color(0xFF236A5B)],
          ),
          borderRadius: BorderRadius.circular(AppRadius.xl),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(AppRadius.xl),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(AppSpace.xl),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 64,
                      height: 64,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(AppRadius.lg),
                      ),
                      child: ExcludeSemantics(
                        child: Text(
                          article.emoji,
                          style: const TextStyle(fontSize: 32, height: 1.1),
                        ),
                      ),
                    ),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpace.md,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: paper,
                        borderRadius: BorderRadius.circular(100),
                      ),
                      child: Text(
                        'قصة اليوم',
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: paperInk,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpace.lg),
                Text(
                  '${article.topic}  •  ${relativeAge(article.ageMinutes)}',
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: cream.withValues(alpha: 0.82),
                  ),
                ),
                const SizedBox(height: AppSpace.sm),
                Text(
                  article.title,
                  style: theme.textTheme.headlineMedium?.copyWith(
                    color: cream,
                    height: 1.35,
                  ),
                ),
                const SizedBox(height: AppSpace.sm),
                Text(
                  article.summary,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: cream.withValues(alpha: 0.9),
                  ),
                ),
                const SizedBox(height: AppSpace.xl),
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: AppSpace.md,
                  runSpacing: AppSpace.md,
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.schedule_rounded,
                          size: 17,
                          color: cream.withValues(alpha: 0.85),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          minutesLabel(article.minutes),
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: cream.withValues(alpha: 0.9),
                          ),
                        ),
                      ],
                    ),
                    FilledButton.icon(
                      onPressed: onTap,
                      style: FilledButton.styleFrom(
                        backgroundColor: cream,
                        foregroundColor: const Color(0xFF1B2A26),
                        minimumSize: const Size(48, 48),
                      ),
                      icon: const Icon(Icons.arrow_back_rounded, size: 20),
                      label: const Text('اقرأ القصة'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
