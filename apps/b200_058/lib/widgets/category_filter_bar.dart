import 'package:flutter/material.dart';

import '../models/expense.dart';

class CategoryFilterBar extends StatelessWidget {
  const CategoryFilterBar({
    super.key,
    required this.selected,
    required this.onSelected,
    required this.countFor,
    required this.totalCount,
  });

  final ExpenseCategory? selected;
  final ValueChanged<ExpenseCategory?> onSelected;
  final int Function(ExpenseCategory category) countFor;
  final int totalCount;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 52,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: FilterChip(
              label: Text('All ($totalCount)'),
              selected: selected == null,
              showCheckmark: false,
              onSelected: (_) => onSelected(null),
            ),
          ),
          for (final category in ExpenseCategory.values)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: FilterChip(
                avatar: Icon(category.icon, size: 18),
                label: Text('${category.label} (${countFor(category)})'),
                selected: selected == category,
                showCheckmark: false,
                onSelected: (value) => onSelected(value ? category : null),
              ),
            ),
        ],
      ),
    );
  }
}
