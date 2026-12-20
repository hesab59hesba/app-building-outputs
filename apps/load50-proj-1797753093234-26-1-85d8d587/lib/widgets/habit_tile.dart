import 'package:flutter/material.dart';

import '../theme.dart';

class HabitEmoji extends StatelessWidget {
  const HabitEmoji({
    super.key,
    required this.emoji,
    required this.colorIndex,
    this.size = 48,
    this.dimmed = false,
  });

  final String emoji;
  final int colorIndex;
  final double size;
  final bool dimmed;

  @override
  Widget build(BuildContext context) {
    final accent = habitColor(colorIndex);
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: accent.withValues(alpha: dimmed ? 0.10 : 0.16),
        shape: BoxShape.circle,
      ),
      child: Text(
        emoji,
        textScaler: TextScaler.noScaling,
        style: TextStyle(fontSize: size * 0.46, height: 1),
      ),
    );
  }
}

class HabitCheckMark extends StatelessWidget {
  const HabitCheckMark({super.key, required this.done});

  final bool done;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ExcludeSemantics(
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOutCubic,
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: done ? scheme.success : Colors.transparent,
          shape: BoxShape.circle,
          border: Border.all(
            color: done
                ? scheme.success
                : scheme.onSurfaceVariant.withValues(alpha: 0.45),
            width: 2,
          ),
        ),
        child: Icon(
          Icons.check_rounded,
          size: 22,
          color: done
              ? scheme.onSuccess
              : scheme.onSurfaceVariant.withValues(alpha: 0.35),
        ),
      ),
    );
  }
}

class HabitTile extends StatelessWidget {
  const HabitTile({
    super.key,
    required this.name,
    required this.emoji,
    required this.colorIndex,
    required this.done,
    required this.subtitle,
    required this.onToggle,
  });

  final String name;
  final String emoji;
  final int colorIndex;
  final bool done;
  final String subtitle;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final textTheme = theme.textTheme;
    final radius = BorderRadius.circular(18);

    final background = done
        ? Color.alphaBlend(
            scheme.successContainer.withValues(alpha: 0.72),
            scheme.surfaceContainerHigh,
          )
        : scheme.surfaceContainerHigh;
    final borderColor = done
        ? scheme.successOutline
        : scheme.outlineVariant.withValues(alpha: 0.45);
    final titleColor = done ? scheme.onSuccessContainer : scheme.onSurface;
    final subtitleColor = done
        ? scheme.onSuccessContainer.withValues(alpha: 0.82)
        : scheme.onSurfaceVariant;

    return Semantics(
      button: true,
      checked: done,
      child: MergeSemantics(
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic,
          decoration: BoxDecoration(
            color: background,
            borderRadius: radius,
            border: Border.all(color: borderColor),
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              borderRadius: radius,
              onTap: onToggle,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
                child: Row(
                  children: [
                    HabitEmoji(
                      emoji: emoji,
                      colorIndex: colorIndex,
                      dimmed: done,
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            name,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                              color: titleColor,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            subtitle,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: textTheme.bodySmall?.copyWith(
                              color: subtitleColor,
                              height: 1.3,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 10),
                    HabitCheckMark(done: done),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
