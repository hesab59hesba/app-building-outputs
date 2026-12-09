import 'package:flutter/material.dart';

import '../../services/news_service.dart';
import '../strings.dart';

/// Horizontally scrollable section selector.
class CategoryBar extends StatelessWidget {
  const CategoryBar({
    super.key,
    required this.selected,
    required this.strings,
    required this.onSelect,
  });

  final NewsCategory selected;
  final AppStrings strings;
  final ValueChanged<NewsCategory> onSelect;

  @override
  Widget build(BuildContext context) {
    final List<NewsCategory> categories = NewsCategory.values;
    return SizedBox(
      height: 44,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        itemCount: categories.length,
        itemBuilder: (BuildContext context, int index) {
          final NewsCategory category = categories[index];
          return ChoiceChip(
            label: Text(strings.category(category)),
            selected: category == selected,
            showCheckmark: false,
            labelPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
            onSelected: (bool value) {
              if (value) onSelect(category);
            },
          );
        },
        separatorBuilder: (BuildContext context, int index) =>
            const SizedBox(width: 8),
      ),
    );
  }
}
