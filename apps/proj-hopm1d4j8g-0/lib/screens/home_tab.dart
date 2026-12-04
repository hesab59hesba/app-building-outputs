import 'package:flutter/material.dart';

import '../data.dart';
import 'category_screen.dart';

class HomeTab extends StatelessWidget {
  const HomeTab({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'مرحبًا بك 👋',
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 4),
                Text(
                  'اختر تصنيفًا وابدأ تمرين اليوم من منزلك، لا تحتاج أي معدات!',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: const [
                    Chip(
                      avatar: Icon(Icons.wifi_off, size: 18),
                      label: Text('يعمل أوفلاين'),
                    ),
                    Chip(
                      avatar: Icon(Icons.image, size: 18),
                      label: Text('تمارين بالصور'),
                    ),
                    Chip(
                      avatar: Icon(Icons.timer, size: 18),
                      label: Text('مؤقت مدمج'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Text(
          'التصنيفات',
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: 8),
        for (final category in categories)
          Card(
            margin: const EdgeInsets.only(bottom: 12),
            child: ListTile(
              leading: _EmojiBadge(
                emoji: category.emoji,
                color: Theme.of(context).colorScheme.primaryContainer,
              ),
              title: Text(
                category.name,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              subtitle: Text('${category.exercises.length} تمارين'),
              trailing: const Icon(Icons.chevron_left),
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => CategoryScreen(category: category),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _EmojiBadge extends StatelessWidget {
  final String emoji;
  final Color color;

  const _EmojiBadge({required this.emoji, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 48,
      height: 48,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(12),
      ),
      alignment: Alignment.center,
      child: Text(emoji, style: const TextStyle(fontSize: 26)),
    );
  }
}
