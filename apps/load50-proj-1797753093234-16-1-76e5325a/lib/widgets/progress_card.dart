import 'package:flutter/material.dart';

import '../theme.dart';
import 'progress_ring.dart';

class DayProgressCard extends StatelessWidget {
  const DayProgressCard({
    super.key,
    required this.done,
    required this.total,
  });

  final int done;
  final int total;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final textTheme = theme.textTheme;
    final progress = total == 0 ? 0.0 : done / total;
    final complete = total > 0 && done == total;

    final String message;
    if (total == 0) {
      message = 'Add a habit to start your checklist.';
    } else if (complete) {
      message = 'Every habit checked off. See you tomorrow.';
    } else if (done == 0) {
      message = 'Nothing checked yet. Pick one to get started.';
    } else {
      final left = total - done;
      message = left == 1
          ? 'One habit to go. You are almost there.'
          : '$left to go. You are making progress.';
    }

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Daily progress',
                      style: textTheme.labelLarge?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '$done of $total done',
                      style: textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              ProgressRing(
                value: progress,
                color: complete ? scheme.success : scheme.primary,
                center: Text(
                  '${(progress * 100).round()}%',
                  style: textTheme.labelLarge?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          TweenAnimationBuilder<double>(
            tween: Tween<double>(begin: 0, end: progress),
            duration: const Duration(milliseconds: 400),
            curve: Curves.easeOutCubic,
            builder: (context, animated, child) {
              return ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(
                  value: animated,
                  minHeight: 10,
                  backgroundColor: scheme.surfaceContainerHighest,
                  color: complete ? scheme.success : scheme.primary,
                ),
              );
            },
          ),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                complete
                    ? Icons.celebration_outlined
                    : Icons.auto_awesome_outlined,
                size: 16,
                color: complete ? scheme.success : scheme.onSurfaceVariant,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  message,
                  style: textTheme.bodyMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
