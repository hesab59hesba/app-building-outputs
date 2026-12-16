import 'package:flutter/material.dart';

import '../models/article.dart';
import '../state/app_scope.dart';
import '../theme/app_theme.dart';
import '../utils/arabic_format.dart';
import 'bookmark_button.dart';

class ArticleCard extends StatelessWidget {
  const ArticleCard({
    super.key,
    required this.article,
    required this.onTap,
    this.onToggleSaved,
  });

  final Article article;
  final VoidCallback onTap;
  final VoidCallback? onToggleSaved;

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final saved = state.isSaved(article.id);
    final read = state.isRead(article.id);

    return Material(
      type: MaterialType.transparency,
      child: Ink(
        decoration: BoxDecoration(
          color: scheme.surface,
          borderRadius: BorderRadius.circular(AppRadius.lg),
          border: Border.all(
            color: scheme.outlineVariant.withValues(alpha: 0.65),
          ),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(AppRadius.lg),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpace.md,
              AppSpace.md,
              AppSpace.xs,
              AppSpace.md,
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _EmojiTile(emoji: article.emoji),
                const SizedBox(width: AppSpace.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        article.topic,
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: scheme.primary,
                        ),
                      ),
                      const SizedBox(height: AppSpace.xs),
                      Text(
                        article.title,
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleMedium,
                      ),
                      const SizedBox(height: AppSpace.sm),
                      Wrap(
                        spacing: AppSpace.sm,
                        runSpacing: AppSpace.xs,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          if (read)
                            _MetaBadge(
                              icon: Icons.check_circle_rounded,
                              label: 'تمت القراءة',
                              color: scheme.primary,
                            ),
                          Text(
                            article.source,
                            style: theme.textTheme.labelSmall,
                          ),
                          Text(
                            '•',
                            style: theme.textTheme.labelSmall,
                          ),
                          Text(
                            minutesLabel(article.minutes),
                            style: theme.textTheme.labelSmall,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                BookmarkButton(
                  saved: saved,
                  onPressed:
                      onToggleSaved ?? () => state.toggleSaved(article.id),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _EmojiTile extends StatelessWidget {
  const _EmojiTile({required this.emoji});

  final String emoji;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      width: 56,
      height: 56,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(AppRadius.md + 4),
      ),
      child: ExcludeSemantics(
        child: Text(
          emoji,
          style: const TextStyle(fontSize: 28, height: 1.1),
        ),
      ),
    );
  }
}

class _MetaBadge extends StatelessWidget {
  const _MetaBadge({
    required this.icon,
    required this.label,
    required this.color,
  });

  final IconData icon;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 4,
      runSpacing: 2,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Icon(icon, size: 15, color: color),
        Text(
          label,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(color: color),
        ),
      ],
    );
  }
}

class EmojiArtwork extends StatelessWidget {
  const EmojiArtwork({super.key, required this.emoji, this.size = 64});

  final String emoji;
  final double size;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest.withValues(alpha: 0.7),
        borderRadius: BorderRadius.circular(AppRadius.lg),
      ),
      child: ExcludeSemantics(
        child: Text(
          emoji,
          style: TextStyle(fontSize: size * 0.5, height: 1.1),
        ),
      ),
    );
  }
}

class ArticleList extends StatelessWidget {
  const ArticleList({
    super.key,
    required this.articles,
    required this.onOpen,
  });

  final List<Article> articles;
  final void Function(Article article) onOpen;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (var i = 0; i < articles.length; i++) ...[
          if (i > 0) const SizedBox(height: AppSpace.md),
          ArticleCard(
            article: articles[i],
            onTap: () => onOpen(articles[i]),
          ),
        ],
      ],
    );
  }
}
