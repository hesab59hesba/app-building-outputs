import 'package:flutter/material.dart';

import '../store.dart';
import '../widgets/reminder_tile.dart';
import 'add_reminder_sheet.dart';

/// The pet care reminder list.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, required this.store});

  final ReminderStore store;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: store,
      builder: (context, _) {
        final reminders = store.reminders;
        return Scaffold(
          appBar: AppBar(
            title: const Text('Load test b2load19'),
            actions: [
              Padding(
                padding: const EdgeInsets.only(right: 16),
                child: Center(
                  child: Text(
                    '${store.pendingCount} to do',
                    style: Theme.of(context).textTheme.labelLarge,
                  ),
                ),
              ),
            ],
          ),
          body: reminders.isEmpty
              ? const _EmptyState()
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(12, 8, 12, 96),
                  itemCount: reminders.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 4),
                  itemBuilder: (context, index) {
                    final reminder = reminders[index];
                    return ReminderTile(
                      reminder: reminder,
                      onToggle: () => store.toggleDone(reminder.id),
                      onDelete: () {
                        store.remove(reminder.id);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              'Reminder for ${reminder.petName} deleted',
                            ),
                          ),
                        );
                      },
                    );
                  },
                ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () => showAddReminderSheet(context, store),
            icon: const Icon(Icons.add),
            label: const Text('New reminder'),
          ),
        );
      },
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
            Icons.pets,
            size: 72,
            color: Theme.of(context).colorScheme.outline,
          ),
          const SizedBox(height: 12),
          Text(
            'No reminders yet',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 4),
          Text(
            'Tap "New reminder" to plan your pet care.',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ],
      ),
    );
  }
}
