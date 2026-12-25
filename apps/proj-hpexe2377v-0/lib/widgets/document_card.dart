import 'package:flutter/material.dart';

import '../models/reader_document.dart';
import '../theme/reader_palette.dart';
import '../utils/arabic_format.dart';

enum _CardAction { open, remove }

class DocumentCard extends StatelessWidget {
  const DocumentCard({
    super.key,
    required this.document,
    required this.onOpen,
    required this.onRemove,
  });

  final ReaderDocument document;
  final VoidCallback onOpen;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final cover = CoverSwatch.of(document.tone, scheme);
    final statusColor =
        document.isCompleted ? scheme.primary : scheme.onSurfaceVariant;
    final status = document.isCompleted
        ? 'مكتمل'
        : 'متبقٍ ${minutesLabel(document.remainingMinutes)}';

    return Semantics(
      button: true,
      label: 'افتح ${document.title}',
      child: Material(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(20),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onOpen,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Container(
                  width: 66,
                  height: 88,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: cover.background,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: ExcludeSemantics(
                    child: Text(
                      document.glyph,
                      style: const TextStyle(fontSize: 32, height: 1),
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      Row(
                        children: <Widget>[
                          Expanded(
                            child: Text(
                              document.title,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w700,
                                height: 1.35,
                              ),
                            ),
                          ),
                          PopupMenuButton<_CardAction>(
                            tooltip: 'خيارات الملف',
                            padding: EdgeInsets.zero,
                            onSelected: (action) {
                              switch (action) {
                                case _CardAction.open:
                                  onOpen();
                                case _CardAction.remove:
                                  onRemove();
                              }
                            },
                            itemBuilder: (context) =>
                                <PopupMenuEntry<_CardAction>>[
                              PopupMenuItem<_CardAction>(
                                value: _CardAction.open,
                                child: Row(
                                  children: <Widget>[
                                    Icon(
                                      Icons.menu_book_rounded,
                                      size: 20,
                                      color: scheme.onSurfaceVariant,
                                    ),
                                    const SizedBox(width: 10),
                                    const Text('متابعة القراءة'),
                                  ],
                                ),
                              ),
                              PopupMenuItem<_CardAction>(
                                value: _CardAction.remove,
                                child: Row(
                                  children: <Widget>[
                                    Icon(
                                      Icons.delete_outline_rounded,
                                      size: 20,
                                      color: scheme.error,
                                    ),
                                    const SizedBox(width: 10),
                                    Text(
                                      'إزالة من المكتبة',
                                      style: TextStyle(color: scheme.error),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                            child: SizedBox(
                              width: 48,
                              height: 48,
                              child: Align(
                                alignment: AlignmentDirectional.centerEnd,
                                child: Icon(
                                  Icons.more_horiz_rounded,
                                  size: 22,
                                  color: scheme.onSurfaceVariant,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      Text(
                        '${document.category} • ${document.author}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: <Widget>[
                          Expanded(
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(3),
                              child: LinearProgressIndicator(
                                value: document.libraryProgress,
                                minHeight: 6,
                                backgroundColor: scheme.surfaceContainerHighest,
                                color: cover.foreground,
                                semanticsLabel: 'تقدم القراءة',
                                semanticsValue: percentSemanticsValue(
                                  document.libraryProgress,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            percentLabel(document.libraryProgress),
                            style: theme.textTheme.labelSmall?.copyWith(
                              fontWeight: FontWeight.w800,
                              color: cover.foreground,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: <Widget>[
                          Icon(
                            document.isCompleted
                                ? Icons.check_circle_rounded
                                : Icons.schedule_rounded,
                            size: 16,
                            color: statusColor,
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              status,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: statusColor,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            relativeTimeLabel(document.lastOpenedAt),
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: scheme.onSurfaceVariant,
                              fontWeight: FontWeight.w500,
                            ),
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
