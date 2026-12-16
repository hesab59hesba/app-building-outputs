import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/article.dart';
import '../theme/app_theme.dart';

class TopicChips extends StatelessWidget {
  const TopicChips({
    super.key,
    required this.selectedTopics,
    required this.allSelected,
    required this.onToggle,
    required this.onSelectAll,
    this.padding = const EdgeInsets.symmetric(horizontal: AppSpace.xl),
  });

  final Set<String> selectedTopics;
  final bool allSelected;
  final ValueChanged<String> onToggle;
  final VoidCallback onSelectAll;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: padding,
      clipBehavior: Clip.none,
      child: Row(
        children: [
          FilterChip(
            label: const Text('كل الأقسام'),
            selected: allSelected,
            onSelected: (_) {
              HapticFeedback.selectionClick();
              onSelectAll();
            },
          ),
          const SizedBox(width: AppSpace.sm),
          for (final topic in SampleDigest.topics) ...[
            FilterChip(
              label: Text(topic),
              selected: selectedTopics.contains(topic),
              onSelected: (_) {
                HapticFeedback.selectionClick();
                onToggle(topic);
              },
            ),
            const SizedBox(width: AppSpace.sm),
          ],
        ],
      ),
    );
  }
}
