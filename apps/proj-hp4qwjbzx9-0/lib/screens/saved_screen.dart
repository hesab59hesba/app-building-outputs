import 'package:flutter/material.dart';

import '../models/article.dart';
import '../state/app_scope.dart';
import '../theme/app_theme.dart';
import '../utils/arabic_format.dart';
import '../widgets/article_card.dart';
import '../widgets/states.dart';
import 'article_screen.dart';

class SavedScreen extends StatelessWidget {
  const SavedScreen({super.key, required this.onOpenDigest});

  final VoidCallback onOpenDigest;

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final theme = Theme.of(context);
    final saved = state.savedArticles;

    return SafeArea(
      bottom: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpace.xl,
              AppSpace.xl,
              AppSpace.xl,
              AppSpace.lg,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Semantics(
                  header: true,
                  child: Text(
                    'المحفوظات',
                    style: theme.textTheme.displayMedium,
                  ),
                ),
                const SizedBox(height: AppSpace.xs),
                Text(
                  saved.isEmpty
                      ? 'احفظ ما يعجبك لتعود إليه وقتما تشاء.'
                      : countLabel(
                          saved.length,
                          'قصة واحدة محفوظة',
                          'قصتان محفوظتان',
                          'قصص محفوظة',
                        ),
                  style: theme.textTheme.bodySmall,
                ),
              ],
            ),
          ),
          Expanded(
            child: saved.isEmpty
                ? EmptyState(
                    icon: Icons.bookmark_border_rounded,
                    title: 'لا محفوظات بعد',
                    message:
                        'عندما تصادف قصة تريد قراءتها على مهل، اضغط علامة الحفظ وستجدها هنا.',
                    actionLabel: 'تصفح الموجز',
                    actionIcon: Icons.auto_stories_rounded,
                    onAction: onOpenDigest,
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpace.xl,
                      0,
                      AppSpace.xl,
                      AppSpace.xxl,
                    ),
                    itemCount: saved.length,
                    separatorBuilder: (_, __) =>
                        const SizedBox(height: AppSpace.md),
                    itemBuilder: (context, index) {
                      final article = saved[index];
                      return ArticleCard(
                        article: article,
                        onTap: () => _openArticle(context, article),
                      );
                    },
                  ),
          ),
        ],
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
