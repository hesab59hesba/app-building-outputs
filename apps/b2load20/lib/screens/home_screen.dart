import 'package:flutter/material.dart';

import '../models/packing.dart';
import '../packing_scope.dart';
import 'category_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  static const List<IconData> _categoryIcons = [
    Icons.luggage,
    Icons.beach_access,
    Icons.hiking,
    Icons.business_center,
    Icons.celebration,
    Icons.camera_alt,
    Icons.flight,
  ];

  @override
  Widget build(BuildContext context) {
    final data = PackingScope.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Packing Checklist')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _addCategory(context),
        icon: const Icon(Icons.add),
        label: const Text('Category'),
      ),
      body: data.categories.isEmpty
          ? const _EmptyState()
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 88),
              children: [
                _ProgressHeader(data: data),
                const SizedBox(height: 8),
                for (final category in data.categories)
                  _CategoryCard(category: category),
              ],
            ),
    );
  }

  Future<void> _addCategory(BuildContext context) async {
    final data = PackingScope.of(context);
    final nameController = TextEditingController();
    var selectedIcon = _categoryIcons.first;

    final name = await showDialog<String>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('New category'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                autofocus: true,
                decoration: const InputDecoration(
                  labelText: 'Category name',
                  hintText: 'e.g. Beach day',
                ),
                onSubmitted: (value) => Navigator.of(dialogContext).pop(value),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 4,
                children: [
                  for (final icon in _categoryIcons)
                    ChoiceChip(
                      selected: selectedIcon == icon,
                      onSelected: (_) =>
                          setDialogState(() => selectedIcon = icon),
                      label: Icon(icon, size: 20),
                    ),
                ],
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () =>
                  Navigator.of(dialogContext).pop(nameController.text),
              child: const Text('Add'),
            ),
          ],
        ),
      ),
    );

    nameController.dispose();
    if (name != null) data.addCategory(name, selectedIcon);
  }
}

class _ProgressHeader extends StatelessWidget {
  const _ProgressHeader({required this.data});

  final PackingData data;

  @override
  Widget build(BuildContext context) {
    final percent = (data.overallProgress * 100).round();
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.flight_takeoff,
                  color: Theme.of(context).colorScheme.primary,
                ),
                const SizedBox(width: 8),
                Text(
                  'Trip progress',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text('${data.totalPacked} of ${data.totalItems} items packed'),
            const SizedBox(height: 8),
            LinearProgressIndicator(
              value: data.overallProgress,
              minHeight: 8,
              borderRadius: BorderRadius.circular(4),
            ),
            const SizedBox(height: 4),
            Text(
              '$percent% packed',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}

class _CategoryCard extends StatelessWidget {
  const _CategoryCard({required this.category});

  final PackingCategory category;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 6),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => CategoryScreen(categoryId: category.id),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              CircleAvatar(
                backgroundColor:
                    Theme.of(context).colorScheme.primaryContainer,
                foregroundColor:
                    Theme.of(context).colorScheme.onPrimaryContainer,
                child: Icon(category.icon),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      category.name,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 6),
                    LinearProgressIndicator(
                      value: category.progress,
                      minHeight: 6,
                      borderRadius: BorderRadius.circular(3),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      category.items.isEmpty
                          ? 'No items yet'
                          : '${category.packedCount} of ${category.items.length} packed',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.luggage,
            size: 64,
            color: Theme.of(context).colorScheme.outline,
          ),
          const SizedBox(height: 12),
          const Text('No categories yet'),
          const SizedBox(height: 4),
          const Text('Tap the button below to add one.'),
        ],
      ),
    );
  }
}
