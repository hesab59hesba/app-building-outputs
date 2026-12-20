import 'package:flutter/material.dart';

import '../app_state.dart';
import '../widgets/match_tile.dart';
import '../widgets/news_tile.dart';
import '../widgets/section_header.dart';

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({
    super.key,
    required this.state,
    required this.onBrowseMatches,
  });

  final AppState state;
  final VoidCallback onBrowseMatches;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('المفضلة')),
      body: ListenableBuilder(
        listenable: state,
        builder: (context, _) {
          final matches = state.favoriteMatches;
          final news = state.favoriteNews;

          if (matches.isEmpty && news.isEmpty) {
            return _EmptyFavorites(onBrowseMatches: onBrowseMatches);
          }

          return ListView(
            padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
            children: [
              if (matches.isNotEmpty) ...[
                SectionHeader(
                  title: 'المباريات',
                  trailing: '${matches.length}',
                ),
                ...matches.map(
                  (match) => MatchTile(state: state, match: match),
                ),
                const SizedBox(height: 20),
              ],
              if (news.isNotEmpty) ...[
                SectionHeader(title: 'الأخبار', trailing: '${news.length}'),
                ...news.map(
                  (article) => NewsTile(state: state, article: article),
                ),
              ],
            ],
          );
        },
      ),
    );
  }
}

class _EmptyFavorites extends StatelessWidget {
  const _EmptyFavorites({required this.onBrowseMatches});

  final VoidCallback onBrowseMatches;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          padding: const EdgeInsets.all(32),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: constraints.maxHeight > 64
                  ? constraints.maxHeight - 64
                  : 0.0,
            ),
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.bookmark_border,
                    size: 40,
                    color: scheme.onSurfaceVariant,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'لا توجد عناصر محفوظة بعد',
                    style: theme.textTheme.titleMedium,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'أضف مباراة أو خبرًا من التبويبات الأخرى لتجده هنا.',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 24),
                  FilledButton(
                    onPressed: onBrowseMatches,
                    child: const Text('تصفّح المباريات'),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
