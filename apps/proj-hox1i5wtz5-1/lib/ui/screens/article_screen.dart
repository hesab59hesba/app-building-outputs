import 'package:flutter/material.dart';

import '../../models/article.dart';
import '../logo.dart';
import '../strings.dart';
import '../widgets/article_image.dart';

/// In-app reader view for a single story.
///
/// Deep links stay out of scope on purpose: the full story is read on the
/// publisher's site, so the screen surfaces the source, country, language,
/// publish time and a selectable link instead of opening the browser.
class ArticleScreen extends StatelessWidget {
  const ArticleScreen({super.key, required this.article, required this.strings});

  final Article article;
  final AppStrings strings;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme textTheme = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            const NewsyLogo(size: 28),
            const SizedBox(width: 8),
            Text(
              article.domain.isEmpty ? strings.appTitle : article.domain,
              style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
            ),
          ],
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 32),
        children: [
          AspectRatio(
            aspectRatio: 16 / 9,
            child: ArticleImage(url: article.imageUrl, heroTag: article.url),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  article.title,
                  style: textTheme.headlineSmall
                      ?.copyWith(fontWeight: FontWeight.w800, height: 1.3),
                ),
                const SizedBox(height: 16),
                const Divider(height: 1),
                const SizedBox(height: 16),
                _MetaRow(
                  icon: Icons.verified,
                  label: strings.source,
                  value: article.domain.isEmpty ? '—' : article.domain,
                ),
                if (article.sourceCountry.isNotEmpty)
                  _MetaRow(
                    icon: Icons.public,
                    label: strings.country,
                    value: article.sourceCountry,
                  ),
                _MetaRow(
                  icon: Icons.language,
                  label: 'Language',
                  value: article.language.isEmpty ? '—' : article.language,
                ),
                _MetaRow(
                  icon: Icons.schedule,
                  label: strings.published,
                  value: strings.timeAgo(article.publishedAt),
                ),
                const SizedBox(height: 20),
                Text(
                  strings.visitSource,
                  style: textTheme.titleMedium
                      ?.copyWith(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 6),
                Text(
                  strings.visitHint,
                  style:
                      textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
                ),
                const SizedBox(height: 10),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: scheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: SelectableText(
                    article.url,
                    style: textTheme.bodySmall
                        ?.copyWith(color: scheme.primary, height: 1.4),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MetaRow extends StatelessWidget {
  const _MetaRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Icon(icon, size: 18, color: scheme.primary),
          const SizedBox(width: 10),
          Text(
            '$label:',
            style: Theme.of(context)
                .textTheme
                .bodyMedium
                ?.copyWith(color: scheme.onSurfaceVariant),
          ),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              value,
              style: Theme.of(context)
                  .textTheme
                  .bodyMedium
                  ?.copyWith(fontWeight: FontWeight.w600),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}
