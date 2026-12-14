import 'package:flutter/material.dart';

import '../state/workout_log.dart';

/// Compact header showing the running totals for the session.
class SummaryCard extends StatelessWidget {
  const SummaryCard({super.key, required this.log});

  final WorkoutLog log;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final volume = log.totalVolume;

    return Card(
      elevation: 0,
      color: scheme.surfaceContainerHighest,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
        child: Row(
          children: [
            _Stat(label: 'Exercises', value: '${log.exerciseCount}'),
            _Divider(color: scheme.outlineVariant),
            _Stat(label: 'Sets', value: '${log.totalSets}'),
            _Divider(color: scheme.outlineVariant),
            _Stat(label: 'Reps', value: '${log.totalReps}'),
            if (log.hasWeight) ...[
              _Divider(color: scheme.outlineVariant),
              _Stat(
                label: 'Volume',
                value: volume >= 1000
                    ? '${(volume / 1000).toStringAsFixed(1)}k'
                    : volume.toStringAsFixed(0),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Expanded(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            value,
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 2),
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

class _Divider extends StatelessWidget {
  const _Divider({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(width: 1, height: 32, color: color);
  }
}
