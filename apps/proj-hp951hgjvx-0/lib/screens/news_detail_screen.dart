import 'package:flutter/material.dart';

import '../app_state.dart';
import '../models.dart';

class NewsDetailScreen extends StatelessWidget {
  const NewsDetailScreen({
    super.key,
    required this.state,
    required this.article,
  });

  final AppState state;
  final NewsArticle article;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('خبر')),
      body: ListenableBuilder(
        listenable: state,
        builder: (context, _) {
          final favorite = state.isNewsFavorite(article.id);
          return ListView(
            padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
            children: [
              Text(
                article.category,
                style: theme.textTheme.labelLarge?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 12),
              Text(article.title, style: theme.textTheme.headlineSmall),
              const SizedBox(height: 12),
              Text(
                '${article.source} · ${article.timeAgo}',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 24),
              const Divider(),
              const SizedBox(height: 24),
              Text(
                article.summary,
                style: theme.textTheme.bodyLarge?.copyWith(
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 24),
              Text(article.body, style: theme.textTheme.bodyLarge),
              const SizedBox(height: 32),
              FilledButton.icon(
                onPressed: () => state.toggleNewsFavorite(article.id),
                icon: Icon(
                  favorite ? Icons.bookmark : Icons.bookmark_border,
                  size: 20,
                ),
                label: Text(
                  favorite ? 'إزالة من المفضلة' : 'حفظ في المفضلة',
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
