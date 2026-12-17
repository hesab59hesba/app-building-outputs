import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../app.dart';
import '../models/snippet.dart';
import '../theme/app_theme.dart';
import '../utils/arabic_numbers.dart';
import 'code_block.dart';
import 'copy_code_button.dart';

Future<void> showSnippetDetail(BuildContext context, Snippet snippet) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    barrierColor: Colors.black.withValues(alpha: 0.46),
    builder: (context) => SnippetDetailSheet(snippet: snippet),
  );
}

class SnippetDetailSheet extends StatelessWidget {
  const SnippetDetailSheet({super.key, required this.snippet});

  final Snippet snippet;

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final palette = context.palette;
    final saved = state.isSaved(snippet.id);
    final languageLabel = snippet.language.label.toLowerCase();
    final tags = [
      for (final tag in snippet.tags)
        if (tag.trim().toLowerCase() != languageLabel) tag,
    ];

    return DraggableScrollableSheet(
      initialChildSize: 0.9,
      minChildSize: 0.58,
      maxChildSize: 0.96,
      expand: false,
      builder: (context, scrollController) {
        return Material(
          color: scheme.surface,
          clipBehavior: Clip.antiAlias,
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
          ),
          child: Column(
            children: [
              const SizedBox(height: 10),
              Container(
                width: 46,
                height: 4,
                decoration: BoxDecoration(
                  color: palette.border,
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 6, 12, 2),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        'تفاصيل الكود',
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: palette.muted,
                        ),
                      ),
                    ),
                    IconButton(
                      tooltip: 'إغلاق',
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(Icons.close_rounded),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: ListView(
                  controller: scrollController,
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
                  children: [
                    Row(
                      children: [
                        _DetailAvatar(snippet: snippet),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                snippet.author,
                                style: theme.textTheme.titleMedium,
                              ),
                              const SizedBox(height: 2),
                              Text(
                                snippet.metaLine,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: palette.muted,
                                ),
                              ),
                            ],
                          ),
                        ),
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
                                color: snippet.language.color,
                              ),
                              const SizedBox(width: 5),
                              Text(
                                arabicNumber(snippet.saves),
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: palette.muted,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    Text(
                      snippet.title,
                      style: theme.textTheme.headlineMedium,
                    ),
                    const SizedBox(height: 10),
                    Text(
                      snippet.summary,
                      style: theme.textTheme.bodyLarge?.copyWith(
                        color: palette.muted,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        _DetailTag(
                          label: snippet.language.label,
                          color: snippet.language.color,
                        ),
                        for (final tag in tags)
                          _DetailTag(label: tag, color: palette.muted),
                      ],
                    ),
                    const SizedBox(height: 22),
                    CodeBlock(
                      code: snippet.code,
                      language: snippet.language,
                      selectable: true,
                      fontSize: 12.5,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'المس الكود لتحديده، أو استخدم زر النسخ بالأسفل.',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: palette.muted,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
                decoration: BoxDecoration(
                  color: scheme.surface,
                  border: Border(top: BorderSide(color: palette.border)),
                ),
                child: SafeArea(
                  top: false,
                  child: Row(
                    children: [
                      Expanded(
                        flex: 4,
                        child: OutlinedButton.icon(
                          onPressed: () {
                            HapticFeedback.selectionClick();
                            state.toggleSaved(snippet.id);
                          },
                          style: OutlinedButton.styleFrom(
                            backgroundColor: saved
                                ? scheme.primaryContainer
                                : Colors.transparent,
                            foregroundColor: saved
                                ? scheme.onPrimaryContainer
                                : scheme.onSurface,
                            side: BorderSide(
                              color: saved
                                  ? scheme.primary.withValues(alpha: 0.4)
                                  : palette.border,
                            ),
                          ),
                          icon: Icon(
                            saved
                                ? Icons.bookmark_rounded
                                : Icons.bookmark_border_rounded,
                            size: 20,
                          ),
                          label: Text(saved ? 'محفوظ' : 'احفظ'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        flex: 6,
                        child: CopyCodeButton(
                          snippet: snippet,
                          expanded: true,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _DetailAvatar extends StatelessWidget {
  const _DetailAvatar({required this.snippet});

  final Snippet snippet;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      width: 46,
      height: 46,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: snippet.language.color.withValues(alpha: 0.16),
        shape: BoxShape.circle,
        border: Border.all(
          color: snippet.language.color.withValues(alpha: 0.3),
        ),
      ),
      child: Text(
        snippet.initials,
        style: theme.textTheme.titleMedium?.copyWith(
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}

class _DetailTag extends StatelessWidget {
  const _DetailTag({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = context.palette;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
      decoration: BoxDecoration(
        color: palette.surfaceAlt,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: palette.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 6),
          Text(
            label,
            style: theme.textTheme.labelSmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
