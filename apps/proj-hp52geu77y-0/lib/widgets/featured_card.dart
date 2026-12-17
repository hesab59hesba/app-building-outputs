import 'package:flutter/material.dart';

import '../app.dart';
import '../models/snippet.dart';
import '../theme/app_theme.dart';
import 'code_block.dart';
import 'copy_code_button.dart';
import 'save_button.dart';
import 'snippet_detail_sheet.dart';

class FeaturedCard extends StatelessWidget {
  const FeaturedCard({super.key, required this.snippet});

  final Snippet snippet;

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final theme = Theme.of(context);
    final saved = state.isSaved(snippet.id);

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF173F35).withValues(alpha: 0.26),
            blurRadius: 32,
            offset: const Offset(0, 16),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(28),
        clipBehavior: Clip.antiAlias,
        child: Ink(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [AppTheme.featuredStart, AppTheme.featuredEnd],
              begin: Alignment.topRight,
              end: Alignment.bottomLeft,
            ),
          ),
          child: InkWell(
            onTap: () => showSnippetDetail(context, snippet),
            splashColor: Colors.white.withValues(alpha: 0.06),
            highlightColor: Colors.white.withValues(alpha: 0.03),
            child: Stack(
              children: [
                Positioned(
                  left: -26,
                  bottom: -64,
                  child: IgnorePointer(
                    child: Directionality(
                      textDirection: TextDirection.ltr,
                      child: Text(
                        '</>',
                        style: TextStyle(
                          fontFamily: 'monospace',
                          fontFamilyFallback: const ['Menlo', 'Courier New'],
                          fontSize: 156,
                          fontWeight: FontWeight.w800,
                          color: Colors.white.withValues(alpha: 0.055),
                          height: 1,
                        ),
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 18, 18, 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Flexible(
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 7,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.10),
                                borderRadius: BorderRadius.circular(999),
                                border: Border.all(
                                  color: Colors.white.withValues(alpha: 0.14),
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(
                                    Icons.auto_awesome_rounded,
                                    size: 14,
                                    color: AppTheme.featuredAccent,
                                  ),
                                  const SizedBox(width: 6),
                                  Flexible(
                                    child: Text(
                                      'مختارات اليوم',
                                      style:
                                          theme.textTheme.labelSmall?.copyWith(
                                        color: AppTheme.featuredText,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          SaveButton(
                            saved: saved,
                            onDark: true,
                            onPressed: () => state.toggleSaved(snippet.id),
                          ),
                        ],
                      ),
                      const SizedBox(height: 18),
                      Text(
                        snippet.title,
                        style: theme.textTheme.headlineMedium?.copyWith(
                          color: AppTheme.featuredText,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        snippet.summary,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: AppTheme.featuredMuted,
                        ),
                      ),
                      const SizedBox(height: 18),
                      CodeBlock(
                        code: snippet.code,
                        language: snippet.language,
                        maxLines: 4,
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Container(
                            width: 42,
                            height: 42,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.12),
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: Colors.white.withValues(alpha: 0.18),
                              ),
                            ),
                            child: Text(
                              snippet.initials,
                              style: theme.textTheme.titleMedium?.copyWith(
                                color: AppTheme.featuredText,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  snippet.author,
                                  style: theme.textTheme.labelLarge?.copyWith(
                                    color: AppTheme.featuredText,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  snippet.metaLine,
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    color: AppTheme.featuredMuted,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          CopyCodeButton(
                            snippet: snippet,
                            inverse: true,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
